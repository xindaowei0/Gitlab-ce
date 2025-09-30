# frozen_string_literal: true

module API
  module Mcp
    module Handlers
      # See: https://modelcontextprotocol.io/specification/2025-06-18/schema#listtoolsrequest
      class ListTools
        def initialize(manager)
          @manager = manager
        end

        def invoke(current_user)
          tools_hash = manager.tools

          unless Feature.enabled?(:code_snippet_search_graphqlapi, current_user)
            tools_hash = tools_hash.except('get_code_context')
          end

          tools = tools_hash.map do |name, tool|
            {
              name: name,
              description: tool.description,
              inputSchema: tool.input_schema
            }
          end

          { tools: tools }
        end

        private

        attr_reader :manager
      end
    end
  end
end
