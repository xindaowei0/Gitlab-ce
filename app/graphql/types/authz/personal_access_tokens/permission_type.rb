# frozen_string_literal: true

module Types
  module Authz
    module PersonalAccessTokens
      # rubocop:disable Graphql/AuthorizeTypes -- Authorization handled in the resolver
      class PermissionType < BaseObject
        graphql_name 'PersonalAccessTokenPermission'

        description 'A permission added to a fine-grained personal access token'

        field :name,
          GraphQL::Types::String,
          null: false,
          description: 'Permission name.'

        field :description,
          GraphQL::Types::String,
          null: false,
          description: 'Permission description.'

        field :action,
          GraphQL::Types::String,
          null: false,
          description: 'Permission action.'

        field :resource,
          GraphQL::Types::String,
          null: false,
          description: 'Permission resource.'

        field :boundaries,
          [Types::Authz::PersonalAccessTokens::BoundaryTypeEnum],
          null: false,
          description: 'List of resource types that the permission applies to.'

        def resource
          object.resource.humanize.pluralize
        end
      end
      # rubocop:enable Graphql/AuthorizeTypes
    end
  end
end
