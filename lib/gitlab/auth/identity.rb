# frozen_string_literal: true

module Gitlab
  module Auth
    class Identity
      def self.find(id)
        if Array(id).many?
          fabricate(*id)
        else
          User.find(id)
        end
      end

      def self.fabricate(user_id, scope)
        raise ArgumentError unless user.is_a?(Integer) && scope.is_a?(Hash)

        # Persist scope in SafeRequestStore like in https://gitlab.com/gitlab-org/gitlab/-/merge_requests/173006

        User.find(user_id)
      end

      def initialize(user, scope)
        @user = user
        @scope = scope
      end

      def as_json
        [@user.id, scope.to_hash]
      end
    end
  end
end
