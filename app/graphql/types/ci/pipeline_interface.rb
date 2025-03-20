# frozen_string_literal: true

module Types
  module Ci
    module PipelineInterface
      include BaseInterface

      graphql_name 'PipelineInterface'

      connection_type_class Types::CountableConnectionType

      field :id, GraphQL::Types::ID, null: false,
        description: 'ID of the pipeline.'
      field :path, GraphQL::Types::String, null: true,
        description: "Relative path to the pipeline's page."
      field :user_permissions,
        type: ::Types::PermissionTypes::Ci::Pipeline,
        description: 'Permissions for the current user on the pipeline.',
        null: false,
        method: :itself
      field :project, Types::Projects::ProjectInterface, null: true,
        description: 'Project the pipeline belongs to.'
      field :user,
        type: 'Types::UserType',
        null: true,
        description: 'Pipeline user.'

      orphan_types PipelineMetadataType

      def path
        ::Gitlab::Routing.url_helpers.project_pipeline_path(object.project, object)
      end

      definition_methods do
        def resolve_type(object, context)
          user = context[:current_user]

          return PipelineType if user.can?(:read_pipeline, object)
          return PipelineMetadataType if user.can?(:read_pipeline_metadata, object)

          PipelineType
        end
      end
    end
  end
end
