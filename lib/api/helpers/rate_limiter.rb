# frozen_string_literal: true

module API
  module Helpers
    # == RateLimiter
    #
    # Helper that checks if the rate limit for a given endpoint is throttled by calling the
    # Gitlab::ApplicationRateLimiter module. If the action is throttled for the current user, the request
    # will be logged and an error message will be rendered with a Too Many Requests response status.
    # See app/controllers/concerns/check_rate_limit.rb for Rails controllers version
    module RateLimiter
      def check_rate_limit!(key, scope:, replace_response: false, message: nil, **options)
        return unless Gitlab::ApplicationRateLimiter.throttled_request?(
          request, current_user, key, scope: scope, **options
        )

        # Execute custom logic if block is given
        if block_given?
          # If replace_response is true, use the old behavior where the block replaces the standard response
          return yield if replace_response

          # If replace_response is false (default), execute the block but continue with standard response
          yield
        end

        # If replace_response is true and no block is given, return true to indicate rate limit was hit
        return true if replace_response

        interval_value = options[:interval] || Gitlab::ApplicationRateLimiter.interval(key)
        error_message = message || _('This endpoint has been requested too many times. Try again later.')

        too_many_requests!(
          { error: error_message },
          retry_after: interval_value
        )
      end

      def check_rate_limit_by_user_or_ip!(key, **options)
        check_rate_limit!(key, scope: current_user || ip_address, **options)
      end

      def mark_throttle!(key, scope:)
        Gitlab::ApplicationRateLimiter.throttled?(key, scope: scope)
      end
    end
  end
end
