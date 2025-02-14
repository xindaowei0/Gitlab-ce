# frozen_string_literal: true

module Mutations
  module Users
    module MergeRequestDashboardPreferences
      class Update < BaseMutation
        graphql_name 'CurrentUserUpdateMergeRequestDashboardPreferences'

        argument :show_labels, GraphQL::Types::Boolean,
          required: false,
          description: '.'

        field :current_user,
          Types::CurrentUserType,
          null: true,
          description: '.'

        def resolve(**attributes)
          current_user.merge_request_dashboard_preferences.update(attributes)

          {
            current_user: current_user,
            errors: nil
          }
        end
      end
    end
  end
end
