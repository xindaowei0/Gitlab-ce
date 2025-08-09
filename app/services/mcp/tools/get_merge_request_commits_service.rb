# frozen_string_literal: true

module Mcp
  module Tools
    class GetMergeRequestCommitsService < ApiService
      # See: https://docs.gitlab.com/api/merge_requests/#get-single-mr-commits
      def description
        'Get all commits associated with a merge request.'
      end

      def input_schema
        {
          type: 'object',
          properties: {
            id: {
              type: 'string',
              description: 'The global ID or URL-encoded path of the project.'
            },
            merge_request_iid: {
              type: 'integer',
              description: 'The internal ID of the project merge request.'
            }
          },
          required: %w[id merge_request_iid]
        }
      end

      protected

      def perform(oauth_token, arguments = {})
        project_id = CGI.escape(arguments[:id].to_s)
        merge_request_iid = arguments[:merge_request_iid]

        http_get(oauth_token, "/api/v4/projects/#{project_id}/merge_requests/#{merge_request_iid}/commits")
      end

      private

      def format_success_response(parsed_response)
        # For commits, we expect an array, so we need to handle it differently
        content_text = parsed_response.is_a?(Array) ? "#{parsed_response.length} commits" : parsed_response.to_s

        {
          content: [{ type: 'text', text: content_text }],
          structuredContent: parsed_response,
          isError: false
        }
      end
    end
  end
end
