# frozen_string_literal: true

module Types
  module Namespaces
    module GroupInterface
      include BaseInterface

      graphql_name 'GroupInterface'

      field :id, GraphQL::Types::ID, null: false,
        description: 'ID of the namespace.'
      field :full_name, GraphQL::Types::String, null: false,
        description: 'Full name of the namespace.'
      field :name, GraphQL::Types::String, null: false,
        description: 'Name of the namespace.'
      field :web_url,
        type: GraphQL::Types::String,
        null: false,
        description: 'Web URL of the group.'
      field :avatar_url,
        type: GraphQL::Types::String,
        null: true,
        description: 'Avatar URL of the group.'
      field :user_permissions,
        type: ::Types::PermissionTypes::Group,
        description: 'Permissions for the current user on the resource.',
        null: false,
        method: :itself

      orphan_types GroupMetadataType

      definition_methods do
        def resolve_type(object, context)
          user = context[:current_user]

          return ::Types::GroupType if user.can?(:read_group, object)
          return GroupMetadataType if user.can?(:read_group_metadata, object)

          ::Types::GroupType
        end
      end
    end
  end
end
