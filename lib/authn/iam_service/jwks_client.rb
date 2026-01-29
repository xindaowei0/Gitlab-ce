# frozen_string_literal: true

module Authn
  module IamService
    class JwksClient
      include Gitlab::Utils::StrongMemoize

      JwksFetchFailedError = Class.new(StandardError)
      ConfigurationError = Class.new(StandardError)
      KeyNotFoundError = Class.new(StandardError)

      JWKS_PATH = '/.well-known/jwks.json'
      DEFAULT_CACHE_TTL = 1.hour
      STALE_CACHE_TTL = 5.minutes

      # Only refreshes JWKS when the kid is not found.
      # This prevents DoS attacks where invalid signatures trigger repeated JWKS fetches.
      # TODO: Review this implementation, as DoS is not solved
      def fetch_key_by_kid(kid)
        # First, try to get key from cached JWKS
        keys = fetch_keys
        key = find_key_in_set(keys, kid)
        return key if key

        # In case of kid not found: this might be key rotation, refresh JWKS once
        keys = refresh_keys
        key = find_key_in_set(keys, kid)
        return key if key

        raise KeyNotFoundError, "Key with kid '#{kid}' not found in JWKS"
      end

      private

      def fetch_keys
        Rails.cache.fetch(cache_key) { fetch_and_cache_keys }
      end

      def refresh_keys
        # Save current keys before attempting refresh
        stale_keys = Rails.cache.read(cache_key)

        clear_cache
        fetch_keys
      rescue JwksFetchFailedError => e
        # On fetch failure, restore stale keys with short TTL for graceful degradation
        raise unless stale_keys

        Gitlab::AuthLogger.warn(
          message: 'JWKS refresh failed, using stale cache',
          error: e.message
        )
        Rails.cache.write(cache_key, stale_keys, expires_in: STALE_CACHE_TTL)
        stale_keys
      end

      def clear_cache
        Rails.cache.delete(cache_key)
      end

      def find_key_in_set(keys, kid)
        jwk = keys.find { |key| key[:kid] == kid }
        return unless jwk

        jwk.verify_key
      end

      def fetch_and_cache_keys
        # TODO: Address https://gitlab.com/gitlab-org/gitlab/-/merge_requests/218776#note_3017259649
        response = Gitlab::HTTP.get(endpoint, timeout: 2)

        unless response.success?
          raise JwksFetchFailedError,
            "Failed to fetch JWKS from IAM service"
        end

        begin
          keys = JWT::JWK::Set.new(response.parsed_response)
        rescue JWT::JWKError, ArgumentError
          raise JwksFetchFailedError, "Invalid JWKS format: malformed key data"
        end

        # Store with TTL from response
        ttl = parse_cache_ttl(response) || DEFAULT_CACHE_TTL
        Rails.cache.write(cache_key, keys, expires_in: ttl)

        keys
      rescue Errno::ECONNREFUSED, Net::OpenTimeout, Net::ReadTimeout => e
        Gitlab::ErrorTracking.track_exception(e)
        raise JwksFetchFailedError, "Cannot connect to IAM service"
      end

      def parse_cache_ttl(response)
        cache_control = response.headers['cache-control'] || response.headers['Cache-Control']
        return unless cache_control

        match = cache_control.match(/max-age=(\d+)/i)
        match[1].to_i.seconds if match
      end

      def endpoint
        URI.join(service_url, JWKS_PATH).to_s
      end

      def cache_key
        "iam:jwks:#{service_url}"
      end

      def service_url
        url = Gitlab.config.authn.iam_service.url
        raise ConfigurationError, 'IAM service URL is not configured' if url.nil?

        url
      end
    end
  end
end
