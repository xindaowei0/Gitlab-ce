package circuitbreaker

import (
	"net/http"

	"github.com/sony/gobreaker/v2"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"
)

type roundTripper struct {
	delegate http.RoundTripper
}

func (r roundTripper) RoundTrip(req *http.Request) (res *http.Response, err error) {

	var st gobreaker.Settings
	st.Name = "workhorse"
	gb := gobreaker.NewCircuitBreaker[any](st)

	response, executeErr := gb.Execute(func() (any, error) {

		log.Info("gobreaker before round trip")

		roundtripRes, roundTripErr := r.delegate.RoundTrip(req)
		if roundTripErr != nil {
			return nil, roundTripErr
		}

		log.Info("gobreaker after round trip")

		return roundtripRes, roundTripErr
	})

	if response != nil {
		return response.(*http.Response), nil
	}

	return nil, executeErr
}

func NewRoundTripper(delegate http.RoundTripper) http.RoundTripper {
	return &roundTripper{delegate: delegate}
}
