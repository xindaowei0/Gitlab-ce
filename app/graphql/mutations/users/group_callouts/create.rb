# frozen_string_literal: true

module Mutations
  module Users
    module GroupCallouts
      class Create < ::Mutations::BaseMutation
        graphql_name 'UserGroupCalloutCreate'

        argument :feature_name,
                 GraphQL::Types::String,
                 required: true,
                 description: "Feature name you want to dismiss the callout for."
        argument :group_id, ::Types::GlobalIDType[::Group],
                 required: true,
                 description: 'Group for the callout.'

        field :user_callout, Types::Users::GroupCalloutType,
              null: false,
              description: 'User callout dismissed.'

        def resolve(feature_name:, group_id:)
          callout = ::Users::DismissGroupCalloutService.new(
            container: nil, current_user: current_user, params: { feature_name: feature_name, group_id: group_id }
          ).execute
          errors = errors_on_object(callout)

          {
            user_callout: callout,
            errors: errors
          }
        end
      end
    end
  end
end
