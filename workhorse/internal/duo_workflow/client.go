package duo_workflow

import (
	"context"
	"fmt"
	"io"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/metadata"
	"google.golang.org/grpc/status"

	service "gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/clients/gopb/contract"
	"google.golang.org/grpc"
)

var ErrServerUnavailable = fmt.Errorf("server is unavailable")

type WorkflowStream interface {
	Recv() (*service.Action, error)
	Send(*service.ActionResponse) error
	CloseSend() error
}

type workflowStream struct {
	stream service.DuoWorkflow_ExecuteWorkflowClient
}

func (s *workflowStream) Recv() (*service.Action, error) {
	return s.stream.Recv()
}

func (s *workflowStream) Send(response *service.ActionResponse) error {
	err := s.stream.Send(&service.ClientEvent{
		Response: &service.ClientEvent_ActionResponse{
			ActionResponse: response,
		},
	})
	if err != nil {
		if err == io.EOF {
			// Recv() returns the actual error for client streams.
			_, err = s.stream.Recv()
			return err
		}
		return err
	}
	return nil
}

func (s *workflowStream) CloseSend() error {
	return s.stream.CloseSend()
}


type Interface interface {
	// ExecuteWorkflow starts listening for workflow actions to execute.
	// Make sure to cancel the passed context on error and when WorkflowStream is no longer needed.
	ExecuteWorkflow(ctx context.Context, goal, definition, workflowID string) (WorkflowStream, error)
	Close() error
}

type impl struct {
	conn               *grpc.ClientConn
	client             service.DuoWorkflowClient
	headers map[string]string
}

func New(serverAddr string, headers map[string]string, insecureChannel bool) (Interface, error) {
	conn, err := grpc.NewClient(serverAddr, grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		return nil, err
	}

	c := service.NewDuoWorkflowClient(conn)

	// Start workflow execution
	wf, err := c.ExecuteWorkflow(context.Background())
	if err != nil {
		fmt.Println("Error executing workflow:", err)
	}

	fmt.Println(wf)

	return &impl{
		conn:               conn,
		client:             c,
		headers:            headers,
	}, nil
}

func (c *impl) setAuthHeaders(ctx context.Context) context.Context {
	md := metadata.New(c.headers)

	return metadata.NewOutgoingContext(ctx, md)
}

func (c *impl) ExecuteWorkflow(ctx context.Context, goal, definition, workflowID string) (WorkflowStream, error) {
	ctx = c.setAuthHeaders(ctx)

	stream, err := c.client.ExecuteWorkflow(ctx)
	if err != nil {
		st, ok := status.FromError(err)
		if ok && st.Code() == codes.Unavailable {
			return nil, ErrServerUnavailable
		}
		return nil, err
	}
	err = stream.Send(&service.ClientEvent{
		Response: &service.ClientEvent_StartRequest{
			StartRequest: &service.StartWorkflowRequest{
				ClientVersion:      "1.0",
				WorkflowDefinition: definition,
				Goal:               goal,
				WorkflowID:         workflowID,
				WorkflowMetadata:   "",
			},
		},
	})
	if err != nil {
		if err == io.EOF {
			_, err = stream.Recv()
		}
		return nil, err
	}
	return &workflowStream{
		stream: stream,
	}, nil
}

func (c *impl) Close() error {
	err := c.conn.Close()
	return err
}
