# frozen_string_literal: true

module Gitlab
  module Sessions
    class CacheStore < ActionDispatch::Session::CacheStore
      DELIMITER = '-'

      attr_reader :session_cookie_token_prefix

      def initialize(app, options = {})
        super

        @session_cookie_token_prefix = options.fetch(:session_cookie_token_prefix, "") || ""
      end

      # Overrides https://github.com/rails/rails/blob/v7.2.2.1/actionpack/lib/action_dispatch/middleware/session/cache_store.rb#L37-L46
      def write_session(_env, sid, session, options)
        key = cache_key(sid.private_id)
        if session
          @cache.write(key, session, expires_in: expiry_time(key, default: options[:expire_after]))
        else
          @cache.delete(key)
        end

        sid
      end

      def generate_sid
        delimiter = session_cookie_token_prefix.empty? ? '' : DELIMITER
        Rack::Session::SessionId.new(session_cookie_token_prefix + delimiter + super.public_id)
      end

      private

      # ActionDispatch::Session::CacheStore (superclass) prepends
      # hardcoded "_session_id:" to the cache key which doesn't match
      # the previous implementation of Gitlab::Sessions::RedisStore.
      def cache_key(id)
        id
      end

      def expiry_time(key, default:)
        ttl = default

        return ttl unless Feature.enabled?(:session_expire_from_init, :instance) &&
          Gitlab::CurrentSettings.session_expire_from_init

        # If we're initializing a session, there won't already be a session
        # Only use current session TTL if we have expire session from init enabled
        @cache.redis.with do |redis|
          # redis returns -2 if the key doesn't exist, -1 if no TTL
          ttl_expire = redis.ttl("#{@cache.options[:namespace]}:#{key}")

          # for new sessions, return default ttl, otherwise, keep same ttl
          ttl = ttl_expire if ttl_expire > -1
        end

        ttl
      end
    end
  end
end
