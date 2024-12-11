# frozen_string_literal: true

module Gitlab
  module Auth
    ##
    # Identity class represents identity which we want to use in authorization policies.
    #
    # It decides if an identity is a single or composite identity and finds identity scope.
    #
    class Identity
      STORE_KEY = 'user:composite_identity'
      SIDEKIQ_JOB_ARG = 'sqci' # Sidekiq Composite IdentityIW

      IdentityError = Class.new(StandardError)
      UnexpectedIdentityError = Class.new(IdentityError)
      TooManyIdentitiesLinkedError = Class.new(IdentityError)

      def self.store_from_oauth_token(oauth_token)
        new(primary_user: oauth_token.user, scoped_user: oauth_token.scope_user).tap do |identity|
          identity.store! if identity.composite?
        end
      end

      def self.store_from_ci_job(job)
        return unless Feature.enabled?(:composite_identity_in_ci, job&.user)

        new(primary_user: job.user, scoped_user: job.scoped_user).tap do |identity|
          identity.store! if identity.composite?
        end
      end

      def self.restore_from_sidekiq_job(job)
        ids = Array(job[SIDEKIQ_JOB_ARG])
        return if ids.empty?

        raise IdentityError, 'unexpected number of identities in Sidekiq job' unless ids.size == 2

        new(primary_user: User.find(ids.first), scoped_user: User.find(ids.second)).tap do |identity|
          identity.store! if identity.composite?
        end
      end

      def self.with_composite_identity(primary_user:, scoped_user:)
        previous_identity = current_identity

        new_identity = new(primary_user: primary_user, scoped_user: scoped_user)
        new_identity.store!(override: true) if new_identity.composite?

        result = yield

        result
      ensure
        ::Gitlab::SafeRequestStore[STORE_KEY] = previous_identity
      end

      def self.current_identity
        ::Gitlab::SafeRequestStore[STORE_KEY]
      end

      def self.fetch(primary_user)
        return unless primary_user.is_a?(User)

        identity = current_identity

        if primary_user.has_composite_identity? && identity.nil?
          raise MissingCompositeIdentityError, 'primary user requires composite identity to be tracked'
        end

        return unless identity&.primary_user == primary_user

        identity
      end

      attr_reader :primary_user, :scoped_user

      def initialize(primary_user:, scoped_user:)
        @primary_user = primary_user
        @scoped_user = scoped_user
      end

      def composite?
        primary_user.has_composite_identity? && composite_identity_enabled?
      end

      def store_in_job(job)
        job[SIDEKIQ_JOB_ARG] = [primary_user.id, scoped_user.id]
      end

      def store!(override: false)
        return unless primary_user.is_a?(User) && scoped_user.is_a?(User)

        raise UnexpectedIdentityError, 'primary_user is not composite' unless composite?
        raise UnexpectedIdentityError, 'scoped_user is composite' if scoped_user.has_composite_identity?
        raise TooManyIdentitiesLinkedError if !override && self.class.current_identity.present?

        ::Gitlab::SafeRequestStore[STORE_KEY] = self
      end

      # TODO: rename this or rename store!
      def linked?
        identity = ::Gitlab::SafeRequestStore[STORE_KEY]
        identity && identity.primary_user == primary_user
      end

      def valid?
        return true unless composite?

        linked?
      end

      private

      def composite_identity_enabled?
        Feature.enabled?(:composite_identity, primary_user)
      end
    end
  end
end
