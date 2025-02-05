# frozen_string_literal: true

module Gitlab
  module Middleware
    class RootRedirect
      REDIRECT_STATUS = 301
      CACHE_CONTROL_HEADER = 'no-cache, no-store, must-revalidate'

      def initialize(app)
        @app = app
      end

      def call(env)
        status, headers, body = @app.call(env)

        if redirect_enabled?(env)
          headers['Cache-Control'] = CACHE_CONTROL_HEADER
          status = REDIRECT_STATUS
        end

        [status, headers, body]
      end

      private

      def redirect_enabled?(env)
        Gitlab::CurrentSettings.current_application_settings.root_redirect && env['PATH_INFO'] == '/'
      end
    end
  end
end
