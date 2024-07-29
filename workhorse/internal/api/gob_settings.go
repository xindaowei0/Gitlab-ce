package api

import (
	"fmt"
	"net/url"
)

type GOBSettings struct {
	// The location of the GitLab Observability Backend (GOB) instance to connect to.
	Backend string `json:"backend"`
	// Any headers (e.g., Authorization) to send with the upstream request
	Headers map[string]string `json:"headers"`
}

func (g *GOBSettings) Upstream() (*url.URL, error) {
	if g == nil {
		return nil, fmt.Errorf("gob details not specified")
	}
	if g.Backend == "" {
		return nil, fmt.Errorf("gob backend not specified")
	}
	u, err := url.Parse(g.Backend)
	if err != nil {
		return nil, err
	}
	if u.Scheme != "http" && u.Scheme != "https" {
		return nil, fmt.Errorf("gob only supports http/https protocols")
	}
	return u, nil
}
