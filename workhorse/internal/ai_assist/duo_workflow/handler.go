package duo_workflow

import (
	"fmt"
	"net"
	"net/http"
	"net/url"
	"strings"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/helper/fail"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"

	"github.com/gorilla/websocket"
)

var upgrader = websocket.Upgrader{
	// Similar to https://github.com/gorilla/websocket/blob/v1.5.3/server.go#L89
	// But checks hostname instead of hosts
	CheckOrigin: func(r *http.Request) bool {
		origin := r.Header["Origin"]
		if len(origin) == 0 {
			return true
		}

		u, err := url.Parse(origin[0])
		if err != nil {
			return false
		}

		reqHost, _, err := net.SplitHostPort(r.Host)
		if err != nil {
			return false
		}

		return strings.EqualFold(u.Hostname(), reqHost)
	},
}

func Handler(rails api.PreAuthorizer) http.Handler {
	return rails.PreAuthorizeHandler(func(w http.ResponseWriter, r *http.Request, a *api.Response) {
		conn, err := upgrader.Upgrade(w, r, nil)
		if err != nil {
			fail.Request(w, r, fmt.Errorf("Failed to upgrade: %v", err))
			return
		}
		defer func() { _ = conn.Close() }()

		dw := a.DuoWorkflow
		client, err := NewClient(dw.ServiceUrl, dw.Headers, dw.Secure)
		if err != nil {
			fail.Request(w, r, fmt.Errorf("Failed to create a Duo Workflow client: %v", err))
			return
		}
		defer func() { _ = client.Close() }()

		wf, err := client.ExecuteWorkflow(r.Context())
		if err != nil {
			fail.Request(w, r, fmt.Errorf("Failed to execute a Duo Workflow: %v", err))
			return
		}
		defer func() { _ = wf.Close() }()

		for {
			_, message, err := conn.ReadMessage()
			if err != nil {
				log.WithRequest(r).WithError(fmt.Errorf("Failed to read a Duo Workflow WS message: %v", err)).Error()
				break
			}

			if err := wf.Send(message); err != nil {
				log.WithRequest(r).WithError(fmt.Errorf("Failed to write a grpc Duo Workflow message: %v", err)).Error()
				break
			}

			message, err = wf.Recv()
			if err != nil {
				log.WithRequest(r).WithError(fmt.Errorf("Failed to read a grpc Duo Workflow message: %v", err)).Error()
				break
			}

			if err := conn.WriteMessage(websocket.BinaryMessage, message); err != nil {
				log.WithRequest(r).WithError(fmt.Errorf("Failed to write a Duo Workflow WS message: %v", err)).Error()
				break
			}
		}
	}, "")
}
