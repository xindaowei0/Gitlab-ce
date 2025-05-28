// Package upload provides middleware for handling request bodies and uploading them to a destination.
package upload

import (
	"context"
	"encoding/json"
	"fmt"
	"math/rand"
	"net/http"
	"net/url"
	"strings"
	"time"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/helper/fail"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/upload/destination"
)

type statusCapture struct {
	statusCode int
	written    bool
}

func (s *statusCapture) Header() http.Header {
	return make(http.Header)
}

func (s *statusCapture) Write(data []byte) (int, error) {
	if !s.written {
		s.statusCode = 200 // Default to 200 if WriteHeader not called
		s.written = true
	}
	return len(data), nil // Pretend we wrote everything
}

func (s *statusCapture) WriteHeader(statusCode int) {
	if !s.written {
		s.statusCode = statusCode
		s.written = true
	}
}

// BodyUploadHandler conforms to the http.Handler interface.
// It also provides an addition function to pass an api.Response.
type BodyUploadHandler interface {
	http.Handler
	ServeHTTPWithAPIResponse(http.ResponseWriter, *http.Request, *api.Response)
}

// RequestBody is a request middleware. It will store the request body to
// a location by determined an api.Response value. It then forwards the
// request to gitlab-rails without the original request body.
func RequestBody(rails PreAuthorizer, h http.Handler, p Preparer) BodyUploadHandler {
	preAuthorizeHandler := rails.PreAuthorizeHandler(func(w http.ResponseWriter, r *http.Request, a *api.Response) {
		processRequestBody(h, p, w, r, a)
	}, "/authorize")
	return &bodyUploadHandlerImpl{preAuthorizeHandler, h, p}
}

type bodyUploadHandlerImpl struct {
	preAuthorizeHandler http.Handler
	httpHandler         http.Handler
	preparer            Preparer
}

func (handler *bodyUploadHandlerImpl) ServeHTTPWithAPIResponse(w http.ResponseWriter, r *http.Request, a *api.Response) {
	processRequestBody(handler.httpHandler, handler.preparer, w, r, a)
}

func (handler *bodyUploadHandlerImpl) ServeHTTP(h http.ResponseWriter, r *http.Request) {
	handler.preAuthorizeHandler.ServeHTTP(h, r)
}

func processRequestBody(h http.Handler, p Preparer, w http.ResponseWriter, r *http.Request, a *api.Response) {
	opts, err := p.Prepare(a)
	if err != nil {
		fail.Request(w, r, fmt.Errorf("RequestBody: preparation failed: %v", err))
		return
	}

	fh, err := destination.Upload(r.Context(), r.Body, r.ContentLength, "upload", opts)
	if err != nil {
		fail.Request(w, r, fmt.Errorf("RequestBody: upload failed: %v", err))
		return
	}

	// The want to send a response as soon as possible when the upload passes without an error
	// To do so and in order to  monitor the left to do processing, a processingID is generated
	// and will then be used by the requester to make sure that the processing finished properly.
	// Generate a unique processing ID for status tracking
	processingID := generateProcessingID()

	// Store processing status (you'll need to implement this)
	setProcessingStatus(processingID, "processing")

	// Send 202 Accepted immediately with status URL
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusAccepted)
	json.NewEncoder(w).Encode(map[string]interface{}{
		"status":        "accepted",
		"processing_id": processingID,
		"status_url":    fmt.Sprintf("/api/v4/uploads/%s/status", processingID),
		"message":       "Upload received, processing in background",
	})

	// Process finalization in background goroutine
	go func() {
		defer func() {
			if r := recover(); r != nil {
				setProcessingStatus(processingID, "failed", fmt.Errorf("background processing panic: %v", r))
			}
		}()

		if err := processFinalization(h, r, fh, processingID); err != nil {
			setProcessingStatus(processingID, "failed", fmt.Errorf("background processing failed: %v", err))
			return
		}

		setProcessingStatus(processingID, "completed")
	}()
}

// Separate function to handle the finalization process
func processFinalization(h http.Handler, r *http.Request, fh *destination.FileHandler, processingID string) error {
	data := url.Values{}
	fields, err := fh.GitLabFinalizeFields("file")
	if err != nil {
		return fmt.Errorf("finalize fields failed: %v", err)
	}

	for k, v := range fields {
		data.Set(k, v)
	}

	// Create a new request for Rails processing
	body := data.Encode()
	req, err := http.NewRequest(r.Method, r.URL.String(), strings.NewReader(body))
	if err != nil {
		return fmt.Errorf("failed to create new request: %v", err)
	}

	// Copy headers from original request
	for key, values := range r.Header {
		for _, value := range values {
			req.Header.Add(key, value)
		}
	}

	req.ContentLength = int64(len(body))
	req.Header.Set("Content-Type", "application/x-www-form-urlencoded")

	// Add processing ID to headers for Rails to track
	req.Header.Set("X-Processing-ID", processingID)

	sft := SavedFileTracker{Request: req}
	sft.Track("file", fh.LocalPath)
	if err := sft.Finalize(context.Background()); err != nil {
		return fmt.Errorf("finalize failed: %v", err)
	}

	// Call Rails handler
	capture := &statusCapture{}
	h.ServeHTTP(capture, req)

	// Check if Rails processing was successful
	if capture.statusCode >= 400 {
		return fmt.Errorf("rails processing failed with status %d", capture.statusCode)
	}

	return nil
}

// Helper functions (you'll need to implement these based on your storage solution)
func generateProcessingID() string {
	// Generate UUID or similar unique identifier
	return fmt.Sprintf("proc_%d_%s", time.Now().Unix(), generateRandomString(8))
}

func generateRandomString(length int) string {
	const charset = "abcdefghijklmnopqrstuvwxyz0123456789"
	b := make([]byte, length)
	for i := range b {
		b[i] = charset[rand.Intn(len(charset))]
	}
	return string(b)
}

func getProcessingStatus(processingID string) string {
	// TBD
	return ""
}

func setProcessingStatus(processingID, status string, err ...error) {
	// TBD
	// Planning to use a map where the key is the processingID and value is the processing status for simplicity.
	// Main issue with it is if workhose crashes or restarts during this time
}
