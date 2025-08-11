# frozen_string_literal: true

module Mcp
  module Tools
    class ApiService < BaseService
      protected

      def http_get(oauth_token, path, query = {})
        response = Gitlab::HTTP.get(build_url(path), request_options(oauth_token), query: query)
        handle_response(response)
      end

      def http_post(oauth_token, path, body)
        options = request_options(oauth_token).merge(body: body.to_json)
        response = Gitlab::HTTP.post(build_url(path), options)
        handle_response(response)
      end

      private

      def format_response_content(_response)
        raise NoMethodError
      end

      def build_url(path)
        Gitlab::Utils.append_path(Gitlab.config.gitlab.url, path)
      end

      def request_options(oauth_token)
        {
          headers: {
            'Content-Type' => 'application/json',
            'Authorization' => "Bearer #{oauth_token}"
          }
        }.tap do |opts|
          if Gitlab.dev_or_test_env?
            # NOTE: MCP requires HTTPS for GDK development
            opts[:verify] = false
          end
        end
      end

      def handle_response(response)
        parsed_response = Gitlab::Json.parse(response.body)

        if response.success?
          ::Mcp::Tools::Response.success(format_response_content(parsed_response), parsed_response)
        else
          message = parsed_response['message'] || "HTTP #{response.code}"
          ::Mcp::Tools::Response.error(message, parsed_response)
        end
      rescue JSON::ParserError => e
        ::Mcp::Tools::Response.error("Invalid JSON response", { message: e.message })
      end
    end
  end
end
