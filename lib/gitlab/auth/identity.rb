# frozen_string_literal: true

module Gitlab
  module Auth
    ##
    # Gitlab::Auth::Identity class represents an identity which is about to get authenticated using various
    # authentication methods we support in GitLab.
    #
    class Identity
      def initialize(user, scope)
        @user = user
        @scope = scope
      end
    end
  end
end
