package duo_workflow

import (
	"net/url"
	"bytes"
	  "strconv"
	"context"
	"fmt"
	"net/http"
	"github.com/gorilla/websocket"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"
	pb "gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/clients/gopb/contract"
	"google.golang.org/protobuf/encoding/protojson"

)

var upgrader = websocket.Upgrader{
	CheckOrigin: func(r *http.Request) bool {
		return true
	},
}

var marshaler = protojson.MarshalOptions{
	Indent:    "  ",
	UseProtoNames: true,
	EmitUnpopulated: true,
}

var unmarshaler = protojson.UnmarshalOptions{
	DiscardUnknown: true,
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

type nullResponseWriter struct {
	header http.Header
	status int
	body bytes.Buffer
}

func (w *nullResponseWriter) Write(p []byte) (int, error) {
	return w.body.Write(p)
}

func (w *nullResponseWriter) Header() http.Header {
	return w.header
}

func (w *nullResponseWriter) WriteHeader(status int) {
	if w.status == 0 {
		w.status = status
	}
}

func Handler(myAPI *api.API, backend http.Handler) http.Handler {
	fmt.Println("Before checking!")
	return myAPI.PreAuthorizeHandler(func(w http.ResponseWriter, r *http.Request, a *api.Response) {
		fmt.Println("Checking!")
		fmt.Println(a.DuoWorkflow)
		fmt.Println(r.Header)

		conn, err := upgrader.Upgrade(w, r, nil)
		if err != nil {
			fmt.Println("Upgrade error:", err)
			return
		}
		defer conn.Close()

		d := a.DuoWorkflow
		client, err := New(d.ServiceUrl, d.Headers, d.Secure)
		if err != nil {
			fmt.Println("Failed to create a client:", err)
			return
		}

		wf, err := client.ExecuteWorkflow(context.Background(), d.Goal, d.Definition, strconv.Itoa(d.Id))
		if err != nil {
			fmt.Println("Error executing workflow:", err)
			return
		}

		for {
			action, err := wf.Recv()
			if err != nil {
				fmt.Println("Error receiving a message from service:", err)
				break
			}

			switch v := action.Action.(type) {
			case *pb.Action_RunHTTPRequest:
				httpRequestAction := action.GetRunHTTPRequest()

				var bodyBuffer bytes.Buffer
				if httpRequestAction.Body != nil {
					bodyBuffer.WriteString(*httpRequestAction.Body)
				}
				fmt.Printf("Executing raw HTTP request: %s\n", bodyBuffer.String())

				reqURL := newURL(r.URL, httpRequestAction.Path).String()
				fmt.Printf("Executing raw HTTP request: %s\n", reqURL)

				req, err := http.NewRequestWithContext(r.Context(), httpRequestAction.Method, reqURL, &bodyBuffer)
				if err != nil {
					fmt.Println("Failed to create a request", err)
					break
				}
				req.Header.Set("Content-Type", "application/json")
				req.Header.Set("Authorization", r.Header.Get("Authorization"))

				nrw := &nullResponseWriter{header: make(http.Header)}
				backend.ServeHTTP(nrw, req)

				fmt.Printf("Raw HTTP response: %s\n", nrw.body.String())

				if err := wf.Send(&pb.ActionResponse{
					RequestID: action.RequestID,
					Response:  nrw.body.String(),
				}); err != nil {
					fmt.Println("Send to service error:", err)
					break
				}

				continue
			default:
				fmt.Printf("Action type %s\n", v)
			}

			message, err := marshaler.Marshal(action)
		        if err != nil {
				fmt.Println("Error marshalling:", err)
		        }

			if err := conn.WriteMessage(websocket.BinaryMessage, message); err != nil {
				fmt.Println("Write error:", err)
				break
			}

			messageType, message, err := conn.ReadMessage()
			if err != nil {
				fmt.Println("Read error:", err)
				break
			}

			fmt.Printf("Received: %s\n", messageType)
			fmt.Printf("Received: %s\n", message)

			ar := &pb.ActionResponse{}
			err = unmarshaler.Unmarshal(message, ar)
			if err != nil {
				fmt.Println("Unmarshal error:", err)
				break
			}

			fmt.Printf("Unmarshalled: %s\n", ar.RequestID)
			fmt.Printf("Unmarshalled: %s\n", ar.Response)

			if err := wf.Send(&pb.ActionResponse{
				RequestID: ar.RequestID,
				Response:  ar.Response,
			}); err != nil {
				fmt.Println("Send to service error:", err)
				break
			}
		}
	}, "")
}
