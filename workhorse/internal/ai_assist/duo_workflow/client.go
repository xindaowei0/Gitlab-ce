package duo_workflow

import (
	"context"
	"crypto/tls"
	"fmt"
	"time"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/credentials"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/keepalive"
	"google.golang.org/grpc/metadata"
	"google.golang.org/grpc/status"

	pb "gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/clients/gopb/contract"
	"google.golang.org/grpc"
)

const MaxMessageSize = 4 * 1024 * 1024 // 4MB

var ErrServerUnavailable = fmt.Errorf("server is unavailable")

type Client struct {
	grpcConn   *grpc.ClientConn
	grpcClient pb.DuoWorkflowClient
	headers    map[string]string
}

func NewClient(serverAddr string, headers map[string]string, secure bool) (*Client, error) {
	opts := []grpc.DialOption{
		grpc.WithKeepaliveParams(keepalive.ClientParameters{
			Time:                20 * time.Second, // send pings every 20 seconds if there is no activity
			PermitWithoutStream: true,
		}),
	}

	if secure {
		tlsConfig := &tls.Config{
			MinVersion: tls.VersionTLS12,
		}
		creds := credentials.NewTLS(tlsConfig)
		opts = append(opts, grpc.WithTransportCredentials(creds))
	} else {
		opts = append(opts, grpc.WithTransportCredentials(insecure.NewCredentials()))
	}

	serviceConfig := `{
	    "methodConfig": [{
	        "name": [{"service": "DuoWorkflow"}],
	        "retryPolicy": {
	            "maxAttempts": 4,
	            "initialBackoff": "0.1s",
	            "maxBackoff": "1s",
	            "backoffMultiplier": 2,
	            "RetryableStatusCodes": [ "UNAVAILABLE" ]
	        }
	    }]
	}`

	callOptions := grpc.WithDefaultCallOptions(grpc.MaxCallRecvMsgSize(MaxMessageSize), grpc.MaxCallSendMsgSize(MaxMessageSize))
	opts = append(opts, grpc.WithDefaultServiceConfig(serviceConfig), callOptions)

	conn, err := grpc.NewClient(serverAddr, opts...)
	if err != nil {
		return nil, err
	}

	return &Client{
		grpcConn:   conn,
		grpcClient: pb.NewDuoWorkflowClient(conn),
		headers:    headers,
	}, nil
}

func (c *Client) ExecuteWorkflow(ctx context.Context) (WorkflowStream, error) {
	ctx = metadata.NewOutgoingContext(ctx, metadata.New(c.headers))

	stream, err := c.grpcClient.ExecuteWorkflow(ctx)
	if err != nil {
		st, ok := status.FromError(err)
		if ok && st.Code() == codes.Unavailable {
			return nil, ErrServerUnavailable
		}
		return nil, err
	}
	return &workflowStream{
		stream: stream,
	}, nil
}

func (c *Client) Close() error {
	return c.grpcConn.Close()
}
