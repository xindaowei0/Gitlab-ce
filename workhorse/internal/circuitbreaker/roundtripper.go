package circuitbreaker

import (
	"bytes"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"time"

	redis "github.com/redis/go-redis/v9"
	"github.com/sony/gobreaker/v2"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/config"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"
)

const (
	Timeout             = 60 * time.Second  // Duration to go to half-open when open
	Interval            = 180 * time.Second // Duration to clear consecutive failures (and other gobreaker.Counts) when closed
	MaxRequests         = 1                 // Number of failed requests to open the circuit breaker when half-open
	ConsecutiveFailures = 5                 // Number of consecutive failures to open the circuit breaker when closed
)

type roundTripper struct {
	delegate http.RoundTripper
	store    *gobreaker.RedisStore
}

func NewRoundTripper(delegate http.RoundTripper, cfg *config.RedisConfig) http.RoundTripper {
	if cfg == nil {
		return delegate
	}

	opt, err := redis.ParseURL(cfg.URL.String())
	if err != nil {
		return delegate
	}

	return &roundTripper{
		delegate: delegate,
		store:    gobreaker.NewRedisStore(opt.Addr),
	}
}

func (r roundTripper) RoundTrip(req *http.Request) (res *http.Response, err error) {
	gb, err := newCircuitBreaker(req, r.store)
	if err != nil {
		return r.delegate.RoundTrip(req)
	}

	response, executeErr := gb.Execute(func() (any, error) {
		roundtripRes, roundTripErr := r.delegate.RoundTrip(req)
		if roundTripErr != nil {
			return nil, roundTripErr
		}

		return roundtripRes, responseToError(roundtripRes)
	})

	if response != nil {
		return response.(*http.Response), nil
	}

	if errors.Is(executeErr, gobreaker.ErrOpenState) {
		errorMsg := "Too many requests: circuit breaker is open"
		resp := &http.Response{
			StatusCode: http.StatusTooManyRequests,
			Body:       io.NopCloser(bytes.NewBufferString(errorMsg)),
			Header:     make(http.Header),
		}

		resp.Header.Set("Retry-After", Timeout.String())

		return resp, nil
	}

	return nil, executeErr
}

func newCircuitBreaker(req *http.Request, store *gobreaker.RedisStore) (*gobreaker.DistributedCircuitBreaker[any], error) {
	var st gobreaker.Settings

	st.Name = getRedisKey(req)
	if st.Name == "" {
		return nil, errors.New("gobreaker: nil key")
	}
	st.MaxRequests = MaxRequests
	st.Timeout = Timeout

	st.OnStateChange = func(name string, from gobreaker.State, to gobreaker.State) {
		log.WithFields(log.Fields{"name": name, "from": from, "to": to}).Info("gobreaker: state change")
	}
	st.ReadyToTrip = func(counts gobreaker.Counts) bool {
		log.WithFields(log.Fields{"counts": counts}).Info("gobreaker: counts")
		return counts.ConsecutiveFailures > ConsecutiveFailures
	}
	st.IsSuccessful = func(err error) bool {
		return err == nil
	}

	return gobreaker.NewDistributedCircuitBreaker[any](store, st)
}

func getRedisKey(req *http.Request) string {
	if req.Body == nil {
		return ""
	}

	bodyBytes, err := io.ReadAll(req.Body)
	if err != nil {
		log.WithError(err).Error("gobreaker: failed to read request body")
		return ""
	}

	// Restore the body for downstream handlers
	req.Body = io.NopCloser(bytes.NewBuffer(bodyBytes))

	// Ssh key_id is present in the JSON body for git ssh requests, and uniquely identifies a user
	var jsonBody map[string]any
	if err := json.Unmarshal(bodyBytes, &jsonBody); err == nil {
		if id, ok := jsonBody["key_id"].(string); ok && id != "" {
			return "gobreaker:key_id:" + id
		}
	}

	return ""
}

// If there was an error in the http response, return an error to be passed into IsSuccessful()
func responseToError(res *http.Response) error {
	if res.StatusCode != 429 {
		return nil
	}

	body, err := io.ReadAll(res.Body)
	if err != nil {
		return errors.New("failed to read response body")
	}

	return errors.New(string(body))
}
