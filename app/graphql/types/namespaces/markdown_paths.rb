# frozen_string_literal: true

module Types
  module Namespaces
    module MarkdownPaths
      include ::Types::BaseInterface
      include ::IssuablesHelper

      graphql_name 'MarkdownPaths'

      TYPE_MAPPINGS = {
        ::Group => ::Types::Namespaces::MarkdownPaths::GroupNamespaceMarkdownPathsType,
        ::Namespaces::ProjectNamespace => ::Types::Namespaces::MarkdownPaths::ProjectNamespaceMarkdownPathsType,
        ::Namespaces::UserNamespace => ::Types::Namespaces::MarkdownPaths::UserNamespaceMarkdownPathsType
      }.freeze

      field :uploads_path,
        GraphQL::Types::String,
        null: true,
        description: 'Uploads path for a given namespace.',
        fallback_value: nil

      field :markdown_preview_path,
        GraphQL::Types::String,
        null: true,
        description: 'Path for the markdown preview for given namespace.',
        fallback_value: nil do
        argument :iid, GraphQL::Types::String,
          required: false,
          description: 'IID of the target item for markdown preview.'
      end

      field :autocomplete_sources_path,
        GraphQL::Types::String,
        null: true,
        description: 'Path for autocomplete sources for a given namespace.',
        fallback_value: nil do
        argument :autocomplete_type, GraphQL::Types::String,
          required: true,
          description: 'Type of autocomplete source (e.g., members, labels, etc.).'
        argument :iid, GraphQL::Types::String,
          required: false,
          description: 'IID of the work item.'
        argument :work_item_type_id, GraphQL::Types::String,
          required: false,
          description: 'ID of the work item type (used for new work items).'
      end

      def self.type_mappings
        TYPE_MAPPINGS
      end

      def self.resolve_type(object, _context)
        type_mappings[object.class] || raise("Unknown GraphQL type for namespace type #{object.class}")
      end

      orphan_types(*type_mappings.values)
    end
  end
end

::Types::Namespaces::MarkdownPaths.prepend_mod
