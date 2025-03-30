# frozen_string_literal: true

module Types
  module Ci
    module PipelineInterface
      include BaseInterface

      graphql_name 'PipelineInterface'

      connection_type_class Types::CountableConnectionType

      field_class ::Types::Ci::PipelineBaseField

      field :id, GraphQL::Types::ID, null: true,
        description: 'ID of the pipeline.'
      field :iid, GraphQL::Types::String, null: true,
        description: 'Internal ID of the pipeline.'
      field :path, GraphQL::Types::String, null: true,
        description: "Relative path to the pipeline's page."
      field :project, Types::Projects::ProjectInterface, null: true,
        description: 'Project the pipeline belongs to.'
      field :user,
        type: 'Types::UserType',
        null: true,
        description: 'Pipeline user.'

      def self.resolve_type(_object, _context)
        PipelineType
      end

      def path
        ::Gitlab::Routing.url_helpers.project_pipeline_path(object.project, object)
      end
    end
  end
end

Types::Ci::PipelineInterface.prepend_mod
