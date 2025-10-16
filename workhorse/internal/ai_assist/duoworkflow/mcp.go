package duoworkflow

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net"
	"net/http"
	"slices"
	"strings"

	pb "gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/clients/gopb/contract"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/api"

	"github.com/modelcontextprotocol/go-sdk/mcp"
)

const gitlabServerName = "gitlab"

type serverSession struct {
	name    string
	cfg     api.McpServerConfig
	session *mcp.ClientSession
}

type toolSession struct {
	originalName string
	session      *mcp.ClientSession
}

type mcpManager interface {
	HasTool(string) bool
	CallTool(context.Context, *pb.Action) (*pb.ClientEvent, error)
	Tools() []*pb.McpTool
	Close() error
}

type manager struct {
	tools              []*pb.McpTool
	toolSessionsByName map[string]*toolSession
	serverSessions     []*serverSession
}

type roundTripper struct {
	next        http.RoundTripper
	headers     map[string]string
	originalReq *http.Request
}

func (t *roundTripper) RoundTrip(r *http.Request) (*http.Response, error) {
	for name, value := range t.headers {
		r.Header.Set(name, value)
	}
	r.Header.Set("User-Agent", "GitLab-Workhorse-Mcp-Client")

	if t.originalReq != nil {
		if clientIP, _, splitHostErr := net.SplitHostPort(t.originalReq.RemoteAddr); splitHostErr == nil {
			var header string
			if prior, ok := t.originalReq.Header["X-Forwarded-For"]; ok {
				header = strings.Join(prior, ", ") + ", " + clientIP
			} else {
				header = clientIP
			}
			r.Header.Set("X-Forwarded-For", header)
		}
	}

	if t.next != nil {
		return t.next.RoundTrip(r)
	}

	return http.DefaultTransport.RoundTrip(r)
}

func newMcpManager(rails *api.API, r *http.Request, servers map[string]api.McpServerConfig) (*manager, error) {
	if len(servers) == 0 {
		return nil, fmt.Errorf("the list of server configs is empty")
	}

	var errs []error
	var sessions []*serverSession

	for serverName, serverCfg := range servers {
		session, err := buildSession(rails, r, serverName, serverCfg)
		if err != nil {
			errs = append(errs, fmt.Errorf("failed to initialize MCP session %s: %v", serverName, err))
			continue
		}

		sessions = append(sessions, session)
	}

	manager := &manager{
		toolSessionsByName: make(map[string]*toolSession),
		serverSessions:     sessions,
	}

	if err := manager.buildTools(r.Context()); err != nil {
		errs = append(errs, err)
	}

	return manager, errors.Join(errs...)
}

func buildSession(rails *api.API, r *http.Request, serverName string, serverCfg api.McpServerConfig) (*serverSession, error) {
	client := mcp.NewClient(&mcp.Implementation{Name: "mcp-client", Version: "v1.0.0"}, nil)

	var transport *mcp.StreamableClientTransport
	if serverName == gitlabServerName {
		transport = &mcp.StreamableClientTransport{
			Endpoint: rails.URL.JoinPath("api/v4/mcp").String(),
			HTTPClient: &http.Client{
				Transport: &roundTripper{
					next:        rails.Client.Transport,
					headers:     serverCfg.Headers,
					originalReq: r,
				},
			},
		}
	} else {
		transport = &mcp.StreamableClientTransport{
			Endpoint: serverCfg.URL,
			HTTPClient: &http.Client{
				Transport: &roundTripper{
					headers:     serverCfg.Headers,
					originalReq: r,
				},
			},
		}
	}

	session, err := client.Connect(r.Context(), transport, nil)
	if err != nil {
		return nil, err
	}

	return &serverSession{name: serverName, cfg: serverCfg, session: session}, err
}

func (m *manager) buildTools(ctx context.Context) error {
	var errs []error

	for _, s := range m.serverSessions {
		toolsResult, err := s.session.ListTools(ctx, &mcp.ListToolsParams{})
		if err != nil {
			errs = append(errs, fmt.Errorf("failed to list tools %s: %v", s.name, err))
			continue
		}

		for _, tool := range toolsResult.Tools {
			schemaBytes, err := json.Marshal(tool.InputSchema)
			if err != nil {
				errs = append(errs, fmt.Errorf("failed to marshal input schema, server: %s, tool: %s, error: %v", s.name, tool.Name, err))
				continue
			}

			// If Tools config is empty, we want to list all tools.
			// However, for GitLab MCP Server, we still want to control the list of tools to gradually introduce it one by one.
			if slices.Contains(s.cfg.Tools, tool.Name) || (s.name != gitlabServerName && len(s.cfg.Tools) == 0) {
				prefixedName := s.name + "_" + tool.Name

				mcpTool := &pb.McpTool{
					Name:        prefixedName,
					Description: tool.Description,
					InputSchema: string(schemaBytes),
				}

				m.tools = append(m.tools, mcpTool)

				m.toolSessionsByName[prefixedName] = &toolSession{
					originalName: tool.Name,
					session:      s.session,
				}
			}
		}
	}

	return errors.Join(errs...)
}

func (m *manager) HasTool(name string) bool {
	if m == nil {
		return false
	}

	_, ok := m.toolSessionsByName[name]
	return ok
}

func (m *manager) Tools() []*pb.McpTool {
	if m == nil {
		return nil
	}

	return m.tools
}

func (m *manager) CallTool(ctx context.Context, action *pb.Action) (*pb.ClientEvent, error) {
	mcpTool := action.GetRunMCPTool()

	log.WithContextFields(ctx, log.Fields{
		"name":       mcpTool.Name,
		"args_size":  len(mcpTool.Args),
		"request_id": action.RequestID,
	}).Info("Calling an MCP tool")

	toolSession, ok := m.toolSessionsByName[mcpTool.Name]
	if !ok {
		return nil, fmt.Errorf("CallTool: unknown tool: %v", mcpTool.Name)
	}

	var arguments map[string]any
	if err := json.Unmarshal([]byte(mcpTool.Args), &arguments); err != nil {
		return nil, fmt.Errorf("CallTool: failed to unmarshal MCP args: %v", err)
	}

	params := &mcp.CallToolParams{
		Name:      toolSession.originalName,
		Arguments: arguments,
	}

	res, err := toolSession.session.CallTool(ctx, params)
	if err != nil {
		return nil, fmt.Errorf("CallTool: failed to call MCP tool: %v", err)
	}

	var content string
	if len(res.Content) == 0 {
		content = "MCP tool response is empty"
	} else {
		if textContent, ok := res.Content[0].(*mcp.TextContent); ok {
			content = textContent.Text
		} else {
			content = "MCP tool response content type not supported"
		}
	}

	// Gitlab MCP Server currently doesn't send status code
	// Let's stub it to 200 until it does
	httpResponse := &pb.HttpResponse{StatusCode: 200}
	if res.IsError {
		httpResponse.Error = content
	} else {
		httpResponse.Body = content
	}

	return &pb.ClientEvent{
		Response: &pb.ClientEvent_ActionResponse{
			ActionResponse: &pb.ActionResponse{
				RequestID: action.RequestID,
				ResponseType: &pb.ActionResponse_HttpResponse{
					HttpResponse: httpResponse,
				},
			},
		},
	}, nil
}

func (m *manager) Close() error {
	if m == nil {
		return nil
	}

	var errs []error
	for _, s := range m.serverSessions {
		errs = append(errs, s.session.Close())
	}

	return errors.Join(errs...)
}
