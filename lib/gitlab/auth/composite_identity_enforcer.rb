# frozen_string_literal: true

module Gitlab
  module Auth
    # Enforces composite identity for OAuth access tokens
    class CompositeIdentityEnforcer
      REQUEST_STORE_KEY = :composite_idenity
      ENFORCED_USERNAMES = ['duo'].freeze

      class << self
        def ensure_if_required(oauth_access_token)
          return unless ENFORCED_USERNAMES.include?(oauth_access_token.user.username)

          delegating_user = extract_user_scope(oauth_access_token)

          raise ::Gitlab::Auth::UnauthorizedError unless delegating_user

          ::Gitlab::SafeRequestStore[REQUEST_STORE_KEY] = delegating_user
        end

        def delegating_user
          ::Gitlab::SafeRequestStore[REQUEST_STORE_KEY]
        end

        private

        def extract_user_scope(oauth_access_token)
          user_scope = oauth_access_token.scopes.find { |scope| scope.match?(/^user:\d+$/) }
          user_id = user_scope&.split(':')&.last
          User.find_by_id(user_id)
        end
      end
    end
  end
end
