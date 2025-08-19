package sendsse

import (
	"context"
	"fmt"
	"net/http"
	"strings"
	"sync"
)

func WriteSSE(event *Event, data *strings.Builder) {
	if event.ID != "" {
		fmt.Fprintf(data, "id: %s\n", event.ID)
	}
	if event.Event != "" {
		fmt.Fprintf(data, "event: %s\n", event.Event)
	}
	if event.Retry > 0 {
		fmt.Fprintf(data, "retry: %d\n", event.Retry)
	}

	for _, line := range strings.Split(event.Data, "\n") {
		fmt.Fprintf(data, "data: %s\n", line)
	}

	data.WriteString("\n")
}

func newFlushingResponseWriter(w http.ResponseWriter) *httpFlushingResponseWriter {

	return &httpFlushingResponseWriter{
		ResponseWriter: w,
		controller:     http.NewResponseController(w), //nolint:bodyclose
	}
}

type httpFlushingResponseWriter struct {
	http.ResponseWriter
	controller *http.ResponseController
}

// Write flushes the response once its written
func (h *httpFlushingResponseWriter) Write(data []byte) (int, error) {

	n, err := h.ResponseWriter.Write(data)
	if err != nil {
		return n, err
	}

	return n, h.controller.Flush()
}

// ClientEventWriter handles writing SSE events
type ClientEventWriter struct {
	writer    *httpFlushingResponseWriter
	closeOnce sync.Once
	ctx       context.Context
	cancel    context.CancelFunc
}

// NewClientEventWriter creates a new SSE event writer
func NewClientEventWriter(w http.ResponseWriter, ctx context.Context, cancel context.CancelFunc) *ClientEventWriter {
	// Set required SSE headers
	w.Header().Set("Content-Type", "text/event-stream")
	w.Header().Set("Cache-Control", "no-cache")
	w.Header().Set("Connection", "keep-alive")

	return &ClientEventWriter{
		writer: newFlushingResponseWriter(w),
		ctx:    ctx,
		cancel: cancel,
	}
}

// Write sends a single SSE event
func (ew *ClientEventWriter) Write(event *Event) error {
	select {
	case <-ew.ctx.Done():
		return ew.ctx.Err()
	default:
		if event == nil {
			return nil
		}

		var data strings.Builder
		WriteSSE(event, &data)

		_, err := ew.writer.Write([]byte(data.String()))
		return err
	}
}

// Close closes the event writer
func (ew *ClientEventWriter) Close() error {
	ew.closeOnce.Do(func() {
		ew.cancel()
	})
	return nil
}
