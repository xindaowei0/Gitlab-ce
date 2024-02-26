# frozen_string_literal: true

module Gitlab
  module Sessions
    class RedisStore < ActionDispatch::Session::RedisStore
      def generate_sid
        Rack::Session::SessionId.new(session_cookie_token_prefix + super.public_id)
      end

      private

      # prefix is added to the cookie value
      def session_cookie_token_prefix
        config_key = :session_cookie_token_prefix
        session_store_config.fetch(config_key, "")
      end

      def session_store_config
        @config ||= if File.exist?(Rails.root.join('config/session_store.yml'))
                      Rails.application.config_for(:session_store)
                    else
                      {}
                    end
      end
    end
  end
end
