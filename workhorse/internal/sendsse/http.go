package sendsse

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"strings"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/helper/fail"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/transport"
)

type httpHandler struct {
	api    *api.API
	params *entryParams
}

func newExternalHttpHandler(api *api.API, params *entryParams) *httpHandler {
	return &httpHandler{
		api:    api,
		params: params,
	}
}

// we expect the body to be different for each request, so it's passed as a parameter
func (e *httpHandler) createNewRequest(w http.ResponseWriter, r *http.Request, body string) (*http.Request, error) {

	newReq, err := http.NewRequest(e.params.Method, e.params.URL, strings.NewReader(body))
	if err != nil {
		sendURLRequestsInvalidData.Inc()
		fail.Request(w, r, fmt.Errorf("SendURL: NewRequest: %v", err))
		return nil, err
	}
	newReq = newReq.WithContext(r.Context())

	for _, header := range rangeHeaderKeys {
		newReq.Header[header] = r.Header[header]
	}

	for key, values := range e.params.Header {
		for _, value := range values {
			newReq.Header.Add(key, value)
		}
	}

	return newReq, nil
}

func (e *httpHandler) handleRequestError(w http.ResponseWriter, r *http.Request, err error) {
	status := http.StatusInternalServerError

	if e.params.TimeoutResponseStatus != 0 && os.IsTimeout(err) {
		status = e.params.TimeoutResponseStatus
	} else if e.params.ErrorResponseStatus != 0 {
		status = e.params.ErrorResponseStatus
	}

	sendURLRequestsRequestFailed.Inc()
	fail.Request(w, r, fmt.Errorf("SendURL: Do request: %v", err), fail.WithStatus(status))
}

func (e *httpHandler) copyResponseHeaders(w http.ResponseWriter, resp *http.Response, responseHeaders map[string][]string) {
	w.Header().Del("Content-Length")

	for key, value := range resp.Header {
		if !preserveHeaderKeys[key] {
			w.Header()[key] = value
		}
	}

	for key, values := range responseHeaders {
		w.Header().Del(key)
		for _, value := range values {
			w.Header().Add(key, value)
		}
	}
}

func CachedClient(params entryParams) *http.Client {
	key := cacheKey{
		requestTimeout:  params.DialTimeout.Duration,
		responseTimeout: params.ResponseHeaderTimeout.Duration,
		allowRedirects:  params.AllowRedirects,
		allowLocalhost:  params.AllowLocalhost,
		ssrfFilter:      params.SSRFFilter,
		allowedURIs:     strings.Join(params.AllowedURIs, ","),
	}
	cachedClient, found := httpClients.Load(key)
	if found {
		return cachedClient.(*http.Client)
	}

	var options []transport.Option

	if params.DialTimeout.Duration != 0 {
		options = append(options, transport.WithDialTimeout(params.DialTimeout.Duration))
	}
	if params.ResponseHeaderTimeout.Duration != 0 {
		options = append(options, transport.WithResponseHeaderTimeout(params.ResponseHeaderTimeout.Duration))
	}
	if params.SSRFFilter {
		options = append(options, transport.WithSSRFFilter(params.AllowLocalhost, params.AllowedURIs))
	}

	client := &http.Client{
		Transport: transport.NewRestrictedTransport(options...),
	}
	if !params.AllowRedirects {
		client.CheckRedirect = httpClientNoRedirect
	}

	httpClients.Store(key, client)

	return client
}

type railsEventHandler struct {
	api    *api.API
	params *entryParams
}

func newRailsEventHandler(api *api.API, params *entryParams) *railsEventHandler {
	return &railsEventHandler{
		api:    api,
		params: params,
	}
}

func (h *railsEventHandler) createRequest(ctx context.Context, events []Event) (*http.Request, error) {
	url := *h.api.URL
	url.Path = h.params.RailsEventsEndpoint

	eventsJsonArray := []map[string]interface{}{}
	for _, event := range events {
		eventsJsonArray = append(eventsJsonArray, map[string]interface{}{
			"event": event.Event,
			"data":  event.Data,
		})
	}

	requestBody := map[string]interface{}{
		"events": eventsJsonArray,
	}

	jsonBody, err := json.Marshal(requestBody)
	if err != nil {
		return nil, fmt.Errorf("failed to marshal request body: %v", err)
	}

	req, err := http.NewRequestWithContext(ctx, "POST", url.String(), bytes.NewBuffer(jsonBody))
	if err != nil {
		return nil, fmt.Errorf("failed to create request: %v", err)
	}

	req.Header.Set("User-Agent", "GitLab-Workhorse")
	req.Header.Set("Content-Type", "application/json")

	for key, values := range h.params.Header {
		for _, value := range values {
			req.Header.Add(key, value)
		}
	}

	return req, nil
}

func (h *railsEventHandler) parseResponse(body []byte) (*[]Event, error) {
	var rawEvents []struct {
		Event string `json:"event"`
		Data  string `json:"data"`
	}

	if err := json.Unmarshal(body, &rawEvents); err != nil {
		return nil, fmt.Errorf("failed to unmarshal response body: %v", err)
	}

	events := make([]Event, len(rawEvents))
	for i, e := range rawEvents {
		events[i] = Event{
			Event: e.Event,
			Data:  e.Data,
		}
	}

	return &events, nil
}

func (h *railsEventHandler) SendEvents(ctx context.Context, events []Event) (*[]Event, error) {
	req, err := h.createRequest(ctx, events)
	if err != nil {
		return nil, err
	}

	resp, err := h.api.DoRequestWithoutRedirects(req)
	if err != nil {
		return nil, fmt.Errorf("SendGitAuditEvent: do request: %v", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("unexpected status code: %s", resp.Status)
	}

	bodyBytes, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, fmt.Errorf("failed to read response body: %v", err)
	}

	return h.parseResponse(bodyBytes)
}
