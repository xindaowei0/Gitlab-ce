// Package chat manages request proxies to GitLab Observability Backend
package chat

import (
	"fmt"
	"io"
	"net/http"
	"time"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/config"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/helper/fail"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"
)

// Proxy manages the authorization and upstream connection to
// GitLab Observability Backend
type Proxy struct {
	version             string
	api                 *api.API
	proxyHeadersTimeout time.Duration
	developmentMode     bool
}

// NewProxy returns a new Proxy for connecting to GitLab Observability Backend
func NewProxy(
	api *api.API,
	version string,
	proxyHeadersTimeout time.Duration,
	cfg config.Config) *Proxy {
	return &Proxy{
		api:                 api,
		version:             version,
		proxyHeadersTimeout: proxyHeadersTimeout,
		developmentMode:     cfg.DevelopmentMode,
	}
}

// func rebaseURL(url *url.URL, onto *url.URL) *url.URL {
// 	newURL := *url
// 	newURL.Scheme = onto.Scheme
// 	newURL.Host = onto.Host
// 	newURL.Path, newURL.RawPath = joinURLPath(url, suffix)

// 	if onto.RawQuery == "" || newURL.RawQuery == "" {
// 		newURL.RawQuery = onto.RawQuery + newURL.RawQuery
// 	} else {
// 		newURL.RawQuery = onto.RawQuery + "&" + newURL.RawQuery
// 	}
// 	return &newURL
// }

func (p *Proxy) Handler() http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if p.api.URL == nil {
			fail.Request(w, r, fmt.Errorf("api URL has not been set"))
			return
		}
		chatRouterURL := *p.api.URL

		log.WithFields(log.Fields{"chatRouterURL": chatRouterURL}).Info("chat request arrived")
		log.WithFields(log.Fields{"EscapedPath": r.URL.EscapedPath()}).Info("chat request arrived")

		chatRouterURL.Path = r.URL.EscapedPath()

		log.WithFields(log.Fields{"chatRouterURL.String()": chatRouterURL.String()}).Info("chat request arrived")

		// Create a new request
		req := &http.Request{
			Method: r.Method,
			URL:    &chatRouterURL,
			Header: r.Header.Clone(),
			Body:   r.Body,
		}
		req = req.WithContext(r.Context())

		// Create a client and send the request
		client := &http.Client{}
		resp, err := client.Do(req)
		if err != nil {
			log.WithFields(log.Fields{"err": err}).Error("Error making the request")
			return
		}
		defer resp.Body.Close()

		// Read the response body
		body, err := io.ReadAll(resp.Body)
		if err != nil {
			log.WithFields(log.Fields{"err": err}).Error("Error reading the response body")
			return
		}

		log.WithFields(log.Fields{"resp.Status": resp.Status}).Info("Response status")
		log.WithFields(log.Fields{"body": string(body)}).Info("Response body")
	})
}
