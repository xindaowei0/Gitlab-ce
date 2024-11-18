# frozen_string_literal: true

module Gitlab
  module Auth
    ##
    # Identity class represents identity which we want to use in authorization policies.
    #
    # It decides if an identity is a single or composite identity and finds identity scope.
    #
    class Identity
      PRIMARY_IDENTITY_KEY = :user_primary_identity
      SCOPED_IDENTITY_KEY = :user_scoped_identity

      def self.build_from_oauth_token(oauth_token)
        ::Gitlab::SafeRequestStore
          .store[PRIMARY_IDENTITY_KEY] = oauth_token.user
        ::Gitlab::SafeRequestStore
          .store[SCOPED_IDENTITY_KEY] = oauth_token.scope_user

        oauth_token.user
      end

      def initialize(user)
        @user = user
      end

      def composite?
        @user.name == 'gitlab-duo' && scope_present?
      end

      def scope_present?
        ::Gitlab::SafeRequestStore.exist?(SCOPED_IDENTITY_KEY)
      end

      def scope
        ::Gitlab::SafeRequestStore.fetch(SCOPED_IDENTITY_KEY) do
          raise ArgumentError, 'composite identity missing'
        end
      end
    end
  end
end
