# frozen_string_literal: true

module Gitlab
  module Middleware
    # Rack middleware that adds Access-Control-Allow-Private-Network header
    # to Jira Connect endpoints for Chrome 142+ Private Network Access support.
    #
    # Chrome 142 introduced Private Network Access checks that block requests from
    # public websites to private/local IP addresses unless the server explicitly
    # consents via the Access-Control-Allow-Private-Network header.
    #
    # This middleware adds the header to both preflight OPTIONS requests and actual
    # requests for Jira Connect endpoints.
    #
    # @see https://developer.chrome.com/blog/local-network-access
    class JiraConnectPrivateNetworkAccess
      JIRA_CONNECT_PATHS = [
        %r{^/-/jira_connect/oauth_application_id},
        %r{^/-/jira_connect/subscriptions}
      ].freeze

      def initialize(app)
        @app = app
      end

      def call(env)
        status, headers, body = @app.call(env)
        headers['Access-Control-Allow-Private-Network'] = 'true' if jira_connect_request?(env)

        [status, headers, body]
      end

      private

      def jira_connect_request?(env)
        path = env['PATH_INFO']
        JIRA_CONNECT_PATHS.any? { |pattern| path.match?(pattern) }
      end
    end
  end
end
