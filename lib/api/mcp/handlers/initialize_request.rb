# frozen_string_literal: true

module API
  module Mcp
    module Handlers
      # See: https://modelcontextprotocol.io/specification/2025-06-18/schema#initializerequest
      class InitializeRequest < Base
        SUPPORTED_PROTOCOL_VERSIONS = %w[
          2025-06-18
          2025-03-26
        ].freeze

        def invoke
          client_version = params[:protocolVersion]

          unless SUPPORTED_PROTOCOL_VERSIONS.include?(client_version)
            raise ArgumentError,
              "Unsupported protocol version. Supported: #{SUPPORTED_PROTOCOL_VERSIONS.join(', ')}.
              Requested: #{client_version.inspect}"
          end

          {
            protocolVersion: client_version,
            capabilities: {
              tools: { listChanged: false }
            },
            serverInfo: {
              name: 'Official GitLab MCP Server',
              version: Gitlab::VERSION
            }
          }
        end
      end
    end
  end
end
