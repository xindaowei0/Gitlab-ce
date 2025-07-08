package duoworkflow

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"net/url"

	pb "gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/clients/gopb/contract"

	"github.com/gorilla/websocket"
	"google.golang.org/protobuf/encoding/protojson"
)

var marshaler = protojson.MarshalOptions{
	UseProtoNames:   true,
	EmitUnpopulated: true,
}

var unmarshaler = protojson.UnmarshalOptions{
	DiscardUnknown: true,
}

type websocketConn interface {
	ReadMessage() (int, []byte, error)
	WriteMessage(int, []byte) error
}

type workflowStream interface {
	Send(*pb.ClientEvent) error
	Recv() (*pb.Action, error)
}

type runner struct {
	client *http.Client
	url    *url.URL
	token  string
	conn   websocketConn
	wf     workflowStream
}

func (r *runner) Execute(ctx context.Context) error {
	errCh := make(chan error, 2)

	go func() {
		for {
			if err := r.handleWebSocketMessage(); err != nil {
				errCh <- err
				return
			}
		}
	}()

	go func() {
		for {
			if err := r.handleAgentFlowMessage(ctx); err != nil {
				errCh <- err
				return
			}
		}
	}()

	return <-errCh
}

func (r *runner) handleWebSocketMessage() error {
	_, message, err := r.conn.ReadMessage()
	if err != nil {
		return fmt.Errorf("failed to read an Agentic WS message: %v", err)
	}

	response := &pb.ClientEvent{}
	if err = unmarshaler.Unmarshal(message, response); err != nil {
		return fmt.Errorf("failed to unmarshal an Agentic WS message: %v", err)
	}

	if err = r.wf.Send(response); err != nil {
		if err == io.EOF {
			// Recv() returns the actual error for client streams.
			_, err = r.wf.Recv()
		}

		return fmt.Errorf("failed to write a grpc Duo Workflow message: %v", err)
	}

	return nil
}

func (r *runner) handleAgentFlowMessage(ctx context.Context) error {
	action, err := r.wf.Recv()
	if err != nil {
		return err
	}

	switch action.Action.(type) {
	case *pb.Action_RunHTTPRequest:
		handler := &runHTTPActionHandler{
			url:    r.url,
			client: r.client,
			token:  r.token,
			action: action,
		}

		event, err := handler.Execute(ctx)
		if err != nil {
			return err
		}

		if err := r.wf.Send(event); err != nil {
			return err
		}
	default:
		message, err := marshaler.Marshal(action)
		if err != nil {
			return err
		}

		if err != nil {
			if err == io.EOF { // Expected error when a workflow ends
				return nil
			}

			return fmt.Errorf("failed to read a grpc Duo Workflow message: %v", err)
		}

		if err = r.conn.WriteMessage(websocket.BinaryMessage, message); err != nil {
			return fmt.Errorf("failed to write a Duo Workflow WS message: %v", err)
		}
	}

	return nil
}
