# frozen_string_literal: true

module Subscriptions # rubocop:disable Gitlab/BoundedContexts -- Follows existing GraphQL pattern
  module User
    class CurrentUserMergeRequestAssigneeUpdated < ::Subscriptions::BaseSubscription
      include Gitlab::Graphql::Laziness

      payload_type Types::CurrentUserType

      def authorized?
        unauthorized! unless current_user

        true
      end
    end
  end
end
