# frozen_string_literal: true

module Gitlab
  module Auth
    ##
    # Gitlab::Auth::User class represents a user identity which is about to get authenticated using various
    # authentication methods we support in GitLab.
    #
    class User
      attr_reader :user, :scope

      def initialize(identity, scope = nil)
        case identity
        when self.class
          @user = identity.user
          @scope = identity.scope

          raise if @scope != scope # TODO
        when ::User
          @user = identity
          @scope = scope
        else
          raise NotImplementedError
        end
      end

      ##
      # Delegate most of the methods to @user
      #
      def method_missing(...)
        user.send(...)
      end

      def respond_to?(method, include_private = false)
        user.respond_to?(method, include_private)
      end

      def respond_to_missing?(method, include_private = false)
        user.respond_to?(method, include_private)
      end

      def self.method_missing(...) # rubocop:disable Layout/ClassStructure -- TODO
        ::User.public_send(...)      # rubocop:disable GitlabSecurity/PublicSend -- TODO
      end

      def self.declarative_policy_class # rubocop:disable Layout/ClassStructure -- TODO
        '::UserPolicy'
      end

      def to_param
        @user.to_param
      end

      def admin?
        @user.admin?
      end

      def can?(action, subject = :global, **opts)
        ::Ability.allowed?(self, action, subject, **opts)
      end

      def access_locked?
        @user.access_locked?
      end

      def blocked?
        @user.blocked?
      end

      def deactivated?
        @user.deactivated?
      end

      def internal?
        @user.internal?
      end

      def confirmed?
        @user.confirmed?
      end
    end
  end
end
