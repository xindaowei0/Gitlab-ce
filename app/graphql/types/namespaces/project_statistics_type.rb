# frozen_string_literal: true

module Types
  module Namespaces
    class ProjectStatisticsType < BaseObject
      graphql_name 'NamespaceProjectStatistics'

      authorize :read_statistics

      field :build_artifacts_size, GraphQL::Types::Float, null: true,
        description: 'Build artifacts size of the project in bytes.'
      field :lfs_objects_size,
        GraphQL::Types::Float,
        null: true,
        description: 'Large File Storage (LFS) object size of the project in bytes.'
      field :packages_size, GraphQL::Types::Float, null: true,
        description: 'Packages size of the project in bytes.'
      field :pipeline_artifacts_size, GraphQL::Types::Float, null: true,
        description: 'CI Pipeline artifacts size in bytes.'
      field :repository_size, GraphQL::Types::Float, null: true,
        description: 'Repository size of the project in bytes.'
      field :snippets_size, GraphQL::Types::Float, null: true,
        description: 'Snippets size of the project in bytes.'
      field :storage_size, GraphQL::Types::Float, null: true,
        description: 'Storage size of the project in bytes.'
      field :uploads_size, GraphQL::Types::Float, null: true,
        description: 'Uploads size of the project in bytes.'
      field :wiki_size, GraphQL::Types::Float, null: true,
        description: 'Wiki size of the project in bytes.'

      def build_artifacts_size
        return unless object.respond_to?(:build_artifacts_size)

        object.build_artifacts_size
      end

      def lfs_objects_size
        return unless object.respond_to?(:lfs_objects_size)

        object.lfs_objects_size
      end

      def packages_size
        return unless object.respond_to?(:packages_size)

        object.packages_size
      end

      def pipeline_artifacts_size
        return unless object.respond_to?(:pipeline_artifacts_size)

        object.pipeline_artifacts_size
      end

      def repository_size
        return unless object.respond_to?(:repository_size)

        object.repository_size
      end

      def snippets_size
        return unless object.respond_to?(:snippets_size)

        object.snippets_size
      end

      def storage_size
        return unless object.respond_to?(:storage_size)

        object.storage_size
      end

      def uploads_size
        return unless object.respond_to?(:uploads_size)

        object.uploads_size
      end

      def wiki_size
        return unless object.respond_to?(:wiki_size)

        object.wiki_size
      end
    end
  end
end
