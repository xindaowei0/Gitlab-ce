# frozen_string_literal: true

module Gitlab
  module Auth
    ##
    # Identity class represents identity which we want to use in authorization policies.
    #
    class Identity
      def initialize(user)
        @user = user
      end

      def composite?
        return false unless @user.is_a?(::User)

        delegating_user.present?
      end

      def delegating_user
        ::Gitlab::Auth::CompositeIdentityEnforcer.delegating_user
      end
    end
  end
end
