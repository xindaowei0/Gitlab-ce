# frozen_string_literal: true

module Mcp
  module Tools
    class GetMergeRequestChangesService < ApiService
      # See: https://docs.gitlab.com/api/merge_requests/#get-single-mr-diffs
      def description
        'Get information about the merge request including its files and changes.'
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

        http_get(oauth_token, "/api/v4/projects/#{project_id}/merge_requests/#{merge_request_iid}/diffs")
      end

      private

      def format_success_response(parsed_response)
        # For diffs, we expect an array of file changes
        if parsed_response.is_a?(Array)
          file_count = parsed_response.length
          content_text = "#{file_count} file#{file_count == 1 ? '' : 's'} changed"
        else
          content_text = parsed_response.to_s
        end

        {
          content: [{ type: 'text', text: content_text }],
          structuredContent: parsed_response,
          isError: false
        }
      end
    end
  end
end
