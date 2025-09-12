# frozen_string_literal: true

module Mcp
  module Tools
    class FetchGitlabResource
      attr_reader :tools

      def self.tool_name
        'fetch_gitlab_resource'
      end

      def initialize(tools)
        @tools = tools
      end

      def description
        "Get gitlab resource like issue or merge request"
      end

      def input_schema
        {
          type: 'object',
          properties: {
            id: {
              type: 'string',
              description: 'The global ID or URL-encoded path of the project.',
              minLength: 1
            },
            iid: {
              type: 'integer',
              description: 'The internal ID of the project merge request.'
            },
            type: {
              type: 'string',
              description: 'Type of Gitlab resource to fetch. Accepted values: issue, merge_request.'
            }
          },
          required: %w[id iid type],
          additionalProperties: false
        }
      end

      def execute(request, params)
        args = params[:arguments]

        tool = tools.find { |tool| tool.name.to_s == "get_#{args[:type]}" }
        raise ArgumentError, 'type is invalid' unless tool

        case args[:type]
        when 'issue'
          arguments = { id: args[:id], issue_iid: args[:iid] }
        when 'merge_request'
          arguments = { id: args[:id], merge_request_iid: args[:iid] }
        end

        params[:arguments] = arguments

        tool.execute(request, params)
      end
    end
  end
end
