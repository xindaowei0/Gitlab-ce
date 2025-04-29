# frozen_string_literal: true

module Types
  module Namespaces
    module UrlLinks
      include ::Types::BaseInterface

      graphql_name 'NamespacesURLLinks'

      TYPE_MAPPINGS = {
        ::Group => ::Types::Namespaces::UrlLinks::GroupLinksType,
        ::Namespaces::ProjectNamespace => ::Types::Namespaces::UrlLinks::ProjectNamespaceLinksType,
        ::Namespaces::UserNamespace => ::Types::Namespaces::UrlLinks::UserNamespaceLinksType
      }.freeze

      field :epics_list,
        GraphQL::Types::String,
        null: true,
        description: 'Namespace epics_list.',
        fallback_value: nil

      field :group_issues,
        GraphQL::Types::String,
        null: true,
        description: 'Namespace group_issues.',
        fallback_value: nil

      field :issues_list,
        GraphQL::Types::String,
        null: true,
        description: 'Namespace issues_list.',
        fallback_value: nil

      field :labels_fetch,
        GraphQL::Types::String,
        null: true,
        description: 'Namespace labels_fetch.',
        fallback_value: nil

      field :labels_manage,
        GraphQL::Types::String,
        null: true,
        description: 'Namespace labels_manage.',
        fallback_value: nil

      field :new_project,
        GraphQL::Types::String,
        null: true,
        description: 'Namespace new_project.',
        fallback_value: nil

      field :report_abuse,
        GraphQL::Types::String,
        null: true,
        description: 'Namespace report_abuse.',
        fallback_value: nil

      def self.type_mappings
        TYPE_MAPPINGS
      end

      def self.resolve_type(object, context)
        type_mappings[object.class] || raise("Unknown GraphQL type for widget #{object}")
      end

      orphan_types(*type_mappings.values)
    end
  end
end
