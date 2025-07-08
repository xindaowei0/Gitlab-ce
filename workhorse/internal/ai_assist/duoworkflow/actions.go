package duoworkflow

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"net/http"
	"net/url"

	pb "gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/clients/gopb/contract"
)

type runHTTPActionHandler struct {
	client *http.Client
	url    *url.URL
	token  string
	action *pb.Action
}

func newURL(from *url.URL, path string) *url.URL {
	newURL, err := url.Parse(path)
	if err != nil {
		return from
	}

	newURL.Scheme = from.Scheme
	newURL.Host = from.Host

	if from.RawQuery == "" || newURL.RawQuery == "" {
		newURL.RawQuery = from.RawQuery + newURL.RawQuery
	} else {
		newURL.RawQuery = from.RawQuery + "&" + newURL.RawQuery
	}
	return newURL
}

func (a *runHTTPActionHandler) Execute(ctx context.Context) (*pb.ClientEvent, error) {
	httpRequestAction := a.action.GetRunHTTPRequest()

	var bodyBuffer bytes.Buffer
	if httpRequestAction.Body != nil {
		bodyBuffer.WriteString(*httpRequestAction.Body)
	}

	reqURL := newURL(a.url, httpRequestAction.Path).String()
	req, err := http.NewRequestWithContext(ctx, httpRequestAction.Method, reqURL, &bodyBuffer)
	if err != nil {
		return nil, err
	}
	req.Header.Set("Authorization", fmt.Sprintf("Bearer %v", a.token))
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("User-Agent", "Agent-Flow-via-GitLab-Workhorse")

	response, err := a.client.Do(req)
	if err != nil {
		return nil, err
	}
	defer func() { _ = response.Body.Close() }()

	body, err := io.ReadAll(response.Body)
	if err != nil {
		return nil, err
	}
	actionResponse := string(body)

	clientEvent := &pb.ClientEvent{
		Response: &pb.ClientEvent_ActionResponse{
			ActionResponse: &pb.ActionResponse{
				RequestID: a.action.RequestID,
				ResponseType: &pb.ActionResponse_HttpResponse{
					HttpResponse: &pb.HttpResponse{
						Body:       actionResponse,
						StatusCode: int32(response.StatusCode),
					},
				},
				Response: actionResponse,
			},
		},
	}

	return clientEvent, nil
}
