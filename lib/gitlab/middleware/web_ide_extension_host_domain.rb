# frozen_string_literal: true

module Gitlab
  module Middleware
    class WebIdeExtensionHostDomain
      def initialize(app)
        @app = app
      end

      def call(env)
        request = ActionDispatch::Request.new(env)

        return @app.call(env) unless handles_request?(request)

        _, headers, body = @app.call(env)

        add_cors_headers(headers, request) if should_add_cors_headers?(request)

        [200, headers, body]
      end

      private

      def handles_request?(request)
        host_header = request.headers['HTTP_HOST']

        return false unless host_header
        return false unless %w[OPTIONS GET].include?(request.method)
        return false unless request.path.start_with?('/assets/')

        host_header.match?(Gitlab.config.gitlab.host) ||
          host_header.match?(::WebIde::ExtensionMarketplace.host_matches_extension_host_regexp)
      end

      def should_add_cors_headers?(request)
        return false unless request.headers['Origin']

        request.headers['Origin'].match?(::WebIde::ExtensionMarketplace.origin_matches_extension_host_regexp)
      end

      def add_cors_headers(headers, request)
        headers['Access-Control-Allow-Origin'] = request.headers['Origin']
        headers['Access-Control-Allow-Methods'] = 'GET, HEAD, OPTIONS'
        headers['Vary'] = 'Origin'
      end
    end
  end
end
