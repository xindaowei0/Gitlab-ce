// Package sendurl provides functionality for sending URLs.
package sendsse

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"slices"
	"sync"
	"time"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"

	"gitlab.com/gitlab-org/labkit/mask"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/config"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/helper/fail"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/senddata"
)

type entry struct{ senddata.Prefix }

type entryParams struct {
	URL                     string
	AllowRedirects          bool
	AllowLocalhost          bool
	AllowedURIs             []string
	SSRFFilter              bool
	DialTimeout             config.TomlDuration
	ResponseHeaderTimeout   config.TomlDuration
	ErrorResponseStatus     int
	TimeoutResponseStatus   int
	Body                    string
	Header                  http.Header
	ResponseHeaders         http.Header
	Method                  string
	API                     *api.API
	RailsEventsEndpoint     string
	InitialEvents           []Event
	RailsEvents             []string
	ClientEvents            []string
	AdditionalRequestEvents []string
}

func (p *entryParams) copy() entryParams {
	return entryParams{
		URL:                     p.URL,
		AllowRedirects:          p.AllowRedirects,
		AllowLocalhost:          p.AllowLocalhost,
		SSRFFilter:              p.SSRFFilter,
		DialTimeout:             p.DialTimeout,
		ResponseHeaderTimeout:   p.ResponseHeaderTimeout,
		ErrorResponseStatus:     p.ErrorResponseStatus,
		TimeoutResponseStatus:   p.TimeoutResponseStatus,
		Body:                    p.Body,
		Header:                  p.Header,
		ResponseHeaders:         p.ResponseHeaders,
		Method:                  p.Method,
		API:                     p.API,
		RailsEventsEndpoint:     p.RailsEventsEndpoint,
		InitialEvents:           p.InitialEvents,
		RailsEvents:             p.RailsEvents,
		ClientEvents:            p.ClientEvents,
		AdditionalRequestEvents: p.AdditionalRequestEvents,
	}
}

type cacheKey struct {
	requestTimeout  time.Duration
	responseTimeout time.Duration
	allowRedirects  bool
	allowLocalhost  bool
	ssrfFilter      bool
	allowedURIs     string
}

var httpClients sync.Map

// SendURLAIGW represents the entry for sending a URL.
var SendURLAIGW = &entry{"send-sse:"}

var rangeHeaderKeys = []string{
	"If-Match",
	"If-Unmodified-Since",
	"If-None-Match",
	"If-Modified-Since",
	"If-Range",
	"Range",
}

// Keep cache headers from the original response, not the proxied response. The
// original response comes from the Rails application, which should be the
// source of truth for caching.
var preserveHeaderKeys = map[string]bool{
	"Cache-Control": true,
	"Expires":       true,
	"Date":          true, // Support for HTTP 1.0 proxies
	"Pragma":        true, // Support for HTTP 1.0 proxies
}

var httpClientNoRedirect = func(_ *http.Request, _ []*http.Request) error {
	return http.ErrUseLastResponse
}

var (
	sendURLRequests = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "gitlab_workhorse_send_sse_requests",
			Help: "How many send SSE requests have been processed",
		},
		[]string{"status"},
	)
	sendURLOpenRequests = promauto.NewGauge(
		prometheus.GaugeOpts{
			Name: "gitlab_workhorse_send_sse_open_requests",
			Help: "Describes how many send SSE requests are open now",
		},
	)
	sendURLBytes = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "gitlab_workhorse_send_sse_bytes",
			Help: "How many bytes were passed with send SSE",
		},
	)

	sendURLRequestsInvalidData   = sendURLRequests.WithLabelValues("invalid-data")
	sendURLRequestsRequestFailed = sendURLRequests.WithLabelValues("request-failed")
	sendURLRequestsSucceeded     = sendURLRequests.WithLabelValues("succeeded")
)

// Add new event channel type
type ClientEventChannel chan *Event
type RailsEventChannel chan *Event

func (e *entry) Inject(w http.ResponseWriter, r *http.Request, sendData string, api *api.API) {
	var params entryParams

	sendURLOpenRequests.Inc()
	defer sendURLOpenRequests.Dec()

	// 1. Validate and unpack the send data
	if err := e.Unpack(&params, sendData); err != nil {
		sendURLRequestsInvalidData.Inc()
		fail.Request(w, r, fmt.Errorf("SendURL: unpack sendData: %v", err))
		return
	}

	// 2. Validate URL
	if params.URL == "" {
		sendURLRequestsInvalidData.Inc()
		fail.Request(w, r, fmt.Errorf("SendURL: URL is empty"))
		return
	}

	// 3. Set default values if not provided
	if params.ErrorResponseStatus == 0 {
		params.ErrorResponseStatus = http.StatusBadGateway
	}
	if params.TimeoutResponseStatus == 0 {
		params.TimeoutResponseStatus = http.StatusGatewayTimeout
	}
	if params.Method == "" {
		params.Method = "GET"
	}

	// 4. Log the request
	log.WithContextFields(r.Context(), log.Fields{
		"url":  mask.URL(params.URL),
		"path": r.URL.Path,
	}).Info("SendURL: sending")

	// 5. Create and run the SSE handler
	handler := NewSSEHandler(api, &params, w)
	if err := handler.HandleRequest(w, r); err != nil {
		sendURLRequestsRequestFailed.Inc()
		log.WithRequest(r).WithError(fmt.Errorf("SendURL: %v", err)).Error()
		return
	}

	sendURLRequestsSucceeded.Inc()
}

func (e *entry) parseEvents(body io.Reader, clientEventChan ClientEventChannel, ctx context.Context, api *api.API, params *entryParams, w http.ResponseWriter, r *http.Request, railsEvents *[]Event) {
	parser := NewParser(body)

	for {
		select {
		case <-ctx.Done():
			return
		default:
			event, err := parser.Next()
			if err == io.EOF {
				return
			}
			if err != nil {
				log.WithError(err).Error("Error parsing event")
				return
			}
			fmt.Printf("Parsed event: %+v\n", event)
			if slices.Contains(params.RailsEvents, event.Event) {
				*railsEvents = append(*railsEvents, *event)
			}
			if slices.Contains(params.ClientEvents, event.Event) {
				select {
				case clientEventChan <- event:
					fmt.Printf("Sent event to channel: %+v\n", event)
				case <-ctx.Done():
					return
				}
			}
		}
	}
}

func (e *entry) streamClientEvents(writer *ClientEventWriter, eventChan ClientEventChannel, ctx context.Context) error {
	for {
		select {
		case <-ctx.Done():
			log.WithContextFields(ctx, log.Fields{}).Info("Context done in streamEvents")
			return ctx.Err()
		case event, ok := <-eventChan:
			if !ok {
				log.WithContextFields(ctx, log.Fields{}).Info("Event channel closed in streamEvents")
				return nil
			}
			fmt.Printf("Received event in streamEvents: %+v\n", event)
			if err := writer.Write(event); err != nil {
				log.WithError(err).Error("Error writing event in streamEvents")
				return err
			}
			sendURLBytes.Add(float64(len(event.Data)))
		}
	}
}
