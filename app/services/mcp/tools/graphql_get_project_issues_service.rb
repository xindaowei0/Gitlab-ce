# frozen_string_literal: true

module Mcp
  module Tools
    class GraphqlGetProjectIssuesService < GraphqlService
      # Register version 0.1.0
      register_version '0.1.0', {
        description: 'Retrieve multiple issues from a project with filtering options',
        input_schema: {
          type: 'object',
          properties: {
            project_path: {
              type: 'string',
              description: 'Full path to the project (e.g., "gitlab-org/gitlab") or project ID'
            },
            iids: {
              type: 'array',
              items: { type: 'string' },
              description: 'Filter by specific issue IIDs (e.g., ["1", "5", "10"])'
            },
            state: {
              type: 'string',
              description: 'Filter by state (opened, closed, locked, all)',
              enum: %w[opened closed locked all]
            },
            label_name: {
              type: 'array',
              items: { type: 'string' },
              description: 'Filter by label names (e.g., ["bug", "feature"])'
            },
            assignee_usernames: {
              type: 'array',
              items: { type: 'string' },
              description: 'Filter by assignee usernames (e.g., ["john_doe", "jane_doe"])'
            },
            author_username: {
              type: 'string',
              description: 'Filter by author username'
            },
            milestone_title: {
              type: 'string',
              description: 'Filter by milestone title'
            },
            limit: {
              type: 'integer',
              description: 'Maximum number of issues to return (default: 20, max: 100)',
              default: 20,
              minimum: 1,
              maximum: 100
            }
          },
          required: ['project_path']
        }
      }

      protected

      def graphql_tool_class
        Gitlab::Graphql::Mcp::Tools::GetProjectIssuesTool
      end

      # Version 0.1.0 implementation
      def perform_0_1_0(arguments = {})
        execute_graphql_tool(arguments)
      end

      # Fallback to 0.1.0 behavior for any unimplemented versions
      override :perform_default
      def perform_default(arguments = {})
        perform_0_1_0(arguments)
      end
    end
  end
end
