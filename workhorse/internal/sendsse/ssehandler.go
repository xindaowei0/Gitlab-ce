package sendsse

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"slices"
	"sync"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"
)

type SSEHandler struct {
	api             *api.API
	params          *entryParams
	clientEventChan ClientEventChannel
	writer          *ClientEventWriter
	ctx             context.Context
	cancel          context.CancelFunc
}

func NewSSEHandler(api *api.API, params *entryParams, w http.ResponseWriter) *SSEHandler {
	ctx, cancel := context.WithCancel(context.Background())
	return &SSEHandler{
		api:             api,
		params:          params,
		clientEventChan: make(ClientEventChannel),
		writer:          NewClientEventWriter(w, ctx, cancel),
		ctx:             ctx,
		cancel:          cancel,
	}
}

func (h *SSEHandler) HandleRequest(w http.ResponseWriter, r *http.Request) error {
	defer h.writer.Close()
	defer close(h.clientEventChan)

	return h.processRequestFlow(w, r, h.params.Body, h.params.InitialEvents)
}

func (h *SSEHandler) processRequestFlow(w http.ResponseWriter, r *http.Request, body string, initialEvents []Event) error {
	// 1. Make HTTP request to external service (AIGW)
	requestHandler := newExternalHttpHandler(h.api, h.params)
	newReq, err := requestHandler.createNewRequest(w, r, body)
	if err != nil {
		return err
	}

	resp, err := CachedClient(*h.params).Do(newReq)
	if err != nil {
		requestHandler.handleRequestError(w, r, err)
		return err
	}
	defer resp.Body.Close()

	// 2. Handle response headers
	requestHandler.copyResponseHeaders(w, resp, h.params.ResponseHeaders)
	w.WriteHeader(resp.StatusCode)

	fmt.Println("initialEvents shayon", h.params.InitialEvents)
	for _, event := range h.params.InitialEvents {
		err := h.writer.Write(&event)
		if err != nil {
			return err
		}
	}

	// 3. Parse events from response (these are both collected for Rails and streamed to the client simultaneously)
	var railsEvents []Event
	if err := h.streamResponse(resp, &railsEvents, w, r); err != nil {
		return err
	}

	// 4. Send events to Rails and process response events
	railsEventHandler := newRailsEventHandler(h.api, h.params)
	responseEvents, err := railsEventHandler.SendEvents(r.Context(), railsEvents)
	fmt.Println("responseEvents shayon", responseEvents)
	if err != nil {
		return fmt.Errorf("failed to send Rails events: %v", err)
	}

	// 5. First, send any client events
	for _, event := range *responseEvents {
		if slices.Contains(h.params.ClientEvents, event.Event) {
			h.clientEventChan <- &event
		}
	}

	// 6. Process additional request (only one is sent right now)
	for _, event := range *responseEvents {
		if slices.Contains(h.params.AdditionalRequestEvents, event.Event) {
			// If Rails tells us to make additional requests, we kick off a new request flow
			if err := h.processRequestFlow(w, r, event.Data, []Event{}); err != nil {
				return err
			}
		}
	}

	return nil
}
func (h *SSEHandler) streamResponse(resp *http.Response, railsEvents *[]Event, w http.ResponseWriter, r *http.Request) error {
	var streamErr error
	var wg sync.WaitGroup
	var streamWg sync.WaitGroup

	// Start parsing events
	wg.Add(1)
	go func() {
		defer wg.Done()
		if err := h.parseEvents(resp.Body, h.clientEventChan, r.Context(), h.api, h.params, w, r, railsEvents); err != nil {
			streamErr = err
		}
	}()

	// Stream events to client
	streamWg.Add(1)
	go func() {
		defer streamWg.Done()
		if err := h.streamClientEvents(h.writer, h.clientEventChan, r.Context()); err != nil {
			streamErr = err
		}
	}()

	// Wait for parsing to complete first
	wg.Wait()

	// If we had a parsing error, return it
	if streamErr != nil {
		return streamErr
	}

	return nil
}

func (h *SSEHandler) handleAdditionalRequest(event Event, w http.ResponseWriter, r *http.Request, params *entryParams) ([]Event, error) {
	newRequestHandler := newExternalHttpHandler(h.api, params)
	newReq, err := newRequestHandler.createNewRequest(w, r, event.Data)
	if err != nil {
		return nil, err
	}

	resp, err := CachedClient(*params).Do(newReq)
	if err != nil {
		newRequestHandler.handleRequestError(w, r, err)
		return nil, err
	}
	defer resp.Body.Close()

	var newEvents []Event
	if err := h.parseEvents(resp.Body, h.clientEventChan, r.Context(), h.api, params, w, r, &newEvents); err != nil {
		return nil, err
	}

	return newEvents, nil
}

func (h *SSEHandler) parseEvents(body io.Reader, clientEventChan ClientEventChannel, ctx context.Context, api *api.API, params *entryParams, w http.ResponseWriter, r *http.Request, railsEvents *[]Event) error {
	parser := NewParser(body)

	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
			event, err := parser.Next()
			if err == io.EOF {
				return nil
			}
			if err != nil {
				return fmt.Errorf("error parsing event: %v", err)
			}

			if slices.Contains(params.RailsEvents, event.Event) {
				*railsEvents = append(*railsEvents, *event)
			}
			if slices.Contains(params.ClientEvents, event.Event) {
				select {
				case clientEventChan <- event:
				case <-ctx.Done():
					return ctx.Err()
				}
			}
		}
	}
}

func (h *SSEHandler) streamClientEvents(writer *ClientEventWriter, eventChan ClientEventChannel, ctx context.Context) error {
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		case event, ok := <-eventChan:
			fmt.Println("event shayon", event)
			if !ok {
				return nil
			}
			if err := writer.Write(event); err != nil {
				return err
			}
			sendURLBytes.Add(float64(len(event.Data)))
		}
	}
}
