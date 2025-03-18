# frozen_string_literal: true

module Types
  module Projects
    module ProjectInterface
      include BaseInterface

      graphql_name 'ProjectInterface'

      field :id, GraphQL::Types::ID, null: false,
        description: 'ID of the namespace.'
      field :name, GraphQL::Types::String,
        null: false,
        description: 'Name of the project (without namespace).'
      field :name_with_namespace, GraphQL::Types::String,
        null: false,
        description: 'Full name of the project with its namespace.'
      field :web_url, GraphQL::Types::String,
        null: true,
        description: 'Web URL of the project.'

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
