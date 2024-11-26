# frozen_string_literal: true

module Gitlab
  module Auth
    # Identity class represents identity which we want to use in authorization policies.
    # It decides if an identity is a single or composite identity and finds identity scope.
    #
    # TODO: rename to `ScopedIdentity`
    class Identity
      IdentityError = Class.new(StandardError)
      UnexpectedIdentityError = Class.new(IdentityError)
      TooManyIdentitiesLinkedError = Class.new(IdentityError)

      STORE_KEY = 'user:composite_identity'
      SIDEKIQ_JOB_ARG = 'sidekiq_scoped_identity'

      def self.store_from_oauth_token(oauth_token)
        ##
        # TODO we need to check respond_to? here because this method is not implemented yet
        #
        return unless oauth_token.respond_to?(:scope_user)

        new(
          primary_user: oauth_token.user,
          scoped_user: oauth_token.scope_user
        ).store!
      end

      def self.restore_from_sidekiq_job(job)
        ids = Array(job[SIDEKIQ_JOB_ARG])
        return if ids.empty?

        raise IdentityError, 'unexpected number of identities in Sidekiq job' unless ids.size == 2

        new(
          primary_user: User.find(ids[0]),
          scoped_user: User.find(ids[1])
        ).store!
      end

      def self.fetch(primary_user)
        return unless primary_user.is_a?(User)

        identity = current_identity
        return unless identity&.primary_user == primary_user

        identify
      end

      def self.current_identity
        ::Gitlab::SafeRequestStore[STORE_KEY]
      end

      attr_reader :primary_user, :scoped_user

      def initialize(primary_user:, scoped_user:)
        @primary_user = primary_user
        @scoped_user = scoped_user
      end

      def store!
        return unless primary_user.is_a?(User) && scoped_user.is_a?(User)

        raise UnexpectedIdentityErorr unless primary_user.has_composite_identity?
        raise UnexpectedIdentityError if scoped_user.has_composite_identity?
        raise TooManyIdentitiesLinkedError if current_identity.present?

        ::Gitlab::SafeRequestStore[STORE_KEY] = self
      end

      def store_in_job(job)
        job[SIDEKIQ_JOB_ARG] = [primary_user.id, scoped_user.id]
      end
    end
  end
end
