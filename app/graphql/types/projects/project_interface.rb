# frozen_string_literal: true

module Types
  module Projects
    module ProjectInterface
      include BaseInterface

      connection_type_class Types::CountableConnectionType

      graphql_name 'ProjectInterface'

      field :id, GraphQL::Types::ID, null: false,
        description: 'ID of the namespace.'
      field :name, GraphQL::Types::String,
        null: false,
        description: 'Name of the project (without namespace).'
      field :name_with_namespace, GraphQL::Types::String,
        null: false,
        description: 'Full name of the project with its namespace.'
      field :description, GraphQL::Types::String,
        null: true,
        description: 'Short description of the project.'
      field :full_path, GraphQL::Types::ID,
        null: false,
        description: 'Full path of the project.'
      field :web_url, GraphQL::Types::String,
        null: true,
        description: 'Web URL of the project.'
      field :avatar_url, GraphQL::Types::String,
        null: true,
        calls_gitaly: true,
        description: 'URL to avatar image file of the project.'
      field :user_permissions,
        type: ::Types::PermissionTypes::Project,
        description: 'Permissions for the current user on the project.',
        null: false,
        method: :itself

      orphan_types ProjectMetadataType

      definition_methods do
        def resolve_type(object, context)
          user = context[:current_user]

          return ::Types::ProjectType if user.can?(:read_project, object)
          return ProjectMetadataType if user.can?(:read_project_metadata, object)

          ::Types::ProjectType
        end
      end
    end
  end
end
