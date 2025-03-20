# frozen_string_literal: true

module Gitlab
  module Middleware
    class JWT
      def initialize(app)
        @app = app
      end

      def call(env)
        response = @app.call(env)
        response[1]['X-Auth-User'] = env['warden'].user.id if env['warden'].user.present?

        response
      end
    end
  end
end
