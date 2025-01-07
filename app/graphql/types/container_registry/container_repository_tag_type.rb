# frozen_string_literal: true

module Types
  module ContainerRegistry
    class ContainerRepositoryTagType < BaseObject
      graphql_name 'ContainerRepositoryTag'

      description 'A tag from a container repository'

      authorize :read_container_image

      expose_permissions Types::PermissionTypes::ContainerRepositoryTag

      field :created_at, Types::TimeType, null: true, description: 'Timestamp when the tag was created.'
      field :digest, GraphQL::Types::String, null: true, description: 'Digest of the tag.'
      field :location, GraphQL::Types::String, null: false, description: 'URL of the tag.'
      field :media_type, GraphQL::Types::String, null: true, description: 'Media type of the tag.'
      field :name, GraphQL::Types::String, null: false, description: 'Name of the tag.'
      field :path, GraphQL::Types::String, null: false, description: 'Path of the tag.'
      field :published_at, Types::TimeType, null: true, description: 'Timestamp when the tag was published.'
      field :referrers, [Types::ContainerRegistry::ContainerRepositoryReferrerType], null: true,
        description: 'Referrers for the tag.'
      field :revision, GraphQL::Types::String, null: true, description: 'Revision of the tag.'
      field :short_revision, GraphQL::Types::String, null: true, description: 'Short revision of the tag.'
      field :total_size, GraphQL::Types::BigInt, null: true, description: 'Size of the tag.'

      field :protection_rules,
        Types::ContainerRegistry::Protection::TagRuleType.connection_type,
        null: true,
        experiment: { milestone: '17.8' },
        description: 'Container repository tag protection rules of the project that matched the name of this tag. ' \
          'Returns an empty array if the `container_registry_protected_tags` feature flag is disabled.'

      def protection_rules
        project = object.repository.project

        return [] unless Feature.enabled?(:container_registry_protected_tags, project)

        project.container_registry_protection_tag_rules.map do |rule|
          rule if Regexp.new(rule.tag_name_pattern).match?(object.name)
        end
      end
    end
  end
end
