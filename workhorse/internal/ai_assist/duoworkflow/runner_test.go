package duoworkflow

import (
	"context"
	"errors"
	"io"
	"net/http"
	"net/url"
	"testing"

	"github.com/gorilla/websocket"
	"github.com/stretchr/testify/require"
	pb "gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/clients/gopb/contract"
)

type mockWebSocketConn struct {
	readMessages  [][]byte
	writeMessages [][]byte
	readIndex     int
	readError     error
	writeError    error
}

func (m *mockWebSocketConn) ReadMessage() (int, []byte, error) {
	if m.readError != nil {
		return 0, nil, m.readError
	}
	if m.readIndex >= len(m.readMessages) {
		return 0, nil, io.EOF
	}
	msg := m.readMessages[m.readIndex]
	m.readIndex++
	return websocket.BinaryMessage, msg, nil
}

func (m *mockWebSocketConn) WriteMessage(_ int, data []byte) error {
	if m.writeError != nil {
		return m.writeError
	}
	m.writeMessages = append(m.writeMessages, data)
	return nil
}

type mockWorkflowStream struct {
	sendEvents  []*pb.ClientEvent
	recvActions []*pb.Action
	recvIndex   int
	sendError   error
	recvError   error
}

func (m *mockWorkflowStream) Send(event *pb.ClientEvent) error {
	if m.sendError != nil {
		return m.sendError
	}
	m.sendEvents = append(m.sendEvents, event)
	return nil
}

func (m *mockWorkflowStream) Recv() (*pb.Action, error) {
	if m.recvError != nil {
		return nil, m.recvError
	}
	if m.recvIndex >= len(m.recvActions) {
		return nil, io.EOF
	}
	action := m.recvActions[m.recvIndex]
	m.recvIndex++
	return action, nil
}

func TestRunner_Execute(t *testing.T) {
	tests := []struct {
		name          string
		wsMessages    [][]byte
		wsReadError   error
		wsWriteError  error
		wfActions     []*pb.Action
		wfSendError   error
		wfRecvError   error
		expectedError bool
	}{
		{
			name:          "websocket read error",
			wsReadError:   errors.New("read error"),
			expectedError: true,
		},
		{
			name:          "workflow recv error",
			wfRecvError:   errors.New("recv error"),
			expectedError: true,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			mockConn := &mockWebSocketConn{
				readMessages: tt.wsMessages,
				readError:    tt.wsReadError,
				writeError:   tt.wsWriteError,
			}
			mockWf := &mockWorkflowStream{
				recvActions: tt.wfActions,
				sendError:   tt.wfSendError,
				recvError:   tt.wfRecvError,
			}

			testURL, _ := url.Parse("http://example.com")
			r := &runner{
				client: &http.Client{},
				url:    testURL,
				token:  "test-token",
				conn:   mockConn,
				wf:     mockWf,
			}

			ctx := context.Background()
			err := r.Execute(ctx)

			if tt.expectedError {
				require.Error(t, err)
			} else {
				require.NoError(t, err)
			}
		})
	}
}

func TestRunner_handleWebSocketMessage(t *testing.T) {
	tests := []struct {
		name          string
		message       []byte
		readError     error
		sendError     error
		expectedError bool
	}{
		{
			name:          "read error",
			readError:     errors.New("read error"),
			expectedError: true,
		},
		{
			name:          "invalid json",
			message:       []byte("invalid json"),
			expectedError: true,
		},
		{
			name:          "send error",
			message:       []byte(`{"type": "test"}`),
			sendError:     errors.New("send error"),
			expectedError: true,
		},
		{
			name:          "send EOF error",
			message:       []byte(`{"type": "test"}`),
			sendError:     io.EOF,
			expectedError: true,
		},
		{
			name:          "successful message handling",
			message:       []byte(`{"type": "test"}`),
			expectedError: false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			mockConn := &mockWebSocketConn{
				readMessages: [][]byte{tt.message},
				readError:    tt.readError,
			}
			mockWf := &mockWorkflowStream{
				sendError: tt.sendError,
			}

			testURL, _ := url.Parse("http://example.com")
			r := &runner{
				client: &http.Client{},
				url:    testURL,
				token:  "test-token",
				conn:   mockConn,
				wf:     mockWf,
			}

			err := r.handleWebSocketMessage()

			if tt.expectedError {
				require.Error(t, err)
			} else {
				require.NoError(t, err)
			}
		})
	}
}

func TestRunner_handleAgentFlowMessage(t *testing.T) {
	tests := []struct {
		name          string
		action        *pb.Action
		recvError     error
		sendError     error
		expectedError bool
	}{
		{
			name:          "recv error",
			recvError:     errors.New("recv error"),
			expectedError: true,
		},
		{
			name: "run http request action",
			action: &pb.Action{
				Action: &pb.Action_RunHTTPRequest{
					RunHTTPRequest: &pb.RunHTTPRequest{},
				},
			},
			expectedError: false,
		},
		{
			name: "default action",
			action: &pb.Action{
				Action: &pb.Action_RunCommand{},
			},
			expectedError: false,
		},
		{
			name: "default action with EOF",
			action: &pb.Action{
				Action: &pb.Action_RunCommand{},
			},
			expectedError: false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			mockConn := &mockWebSocketConn{}
			mockWf := &mockWorkflowStream{
				recvActions: []*pb.Action{tt.action},
				recvError:   tt.recvError,
				sendError:   tt.sendError,
			}

			testURL, _ := url.Parse("http://example.com")
			r := &runner{
				client: &http.Client{},
				url:    testURL,
				token:  "test-token",
				conn:   mockConn,
				wf:     mockWf,
			}

			ctx := context.Background()
			err := r.handleAgentFlowMessage(ctx)

			if tt.expectedError {
				require.Error(t, err)
			} else {
				require.NoError(t, err)
			}
		})
	}
}

func TestRunner_handleAgentFlowMessage_WriteError(t *testing.T) {
	mockConn := &mockWebSocketConn{
		writeError: errors.New("write error"),
	}
	mockWf := &mockWorkflowStream{
		recvActions: []*pb.Action{
			{Action: &pb.Action_RunCommand{}},
		},
	}

	testURL, _ := url.Parse("http://example.com")
	r := &runner{
		client: &http.Client{},
		url:    testURL,
		token:  "test-token",
		conn:   mockConn,
		wf:     mockWf,
	}

	ctx := context.Background()
	err := r.handleAgentFlowMessage(ctx)

	require.Error(t, err)
	require.Contains(t, err.Error(), "failed to write a Duo Workflow WS message")
}
