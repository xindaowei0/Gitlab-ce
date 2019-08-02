# frozen_string_literal: true

module Gitlab
  module Middleware
    class ContentSecurityPolicyNonce
      CSP_NONCE_KEY = :csp_nonce

      def self.nonce
        ::Gitlab::SafeRequestStore[CSP_NONCE_KEY]
      end

      def initialize(app)
        @app = app
      end

      def call(env)
        @env = env
        ::Gitlab::SafeRequestStore[CSP_NONCE_KEY] = request.content_security_policy_nonce

        @app.call(env)
      end

      def request
        @env['actionpack.request'] ||= ActionDispatch::Request.new(@env)
      end
    end
  end
end
