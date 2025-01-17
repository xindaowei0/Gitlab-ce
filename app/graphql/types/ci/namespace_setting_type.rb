# frozen_string_literal: true

module Types
  module Ci
    class NamespaceSettingType < BaseObject
      graphql_name 'NamespaceSetting'

      authorize :read_namespace

      field :pipeline_variables_default_role, GraphQL::Types::String,
        authorize: :admin_project,
        null: true,
        description: 'Indicates the default minimum role required to override pipeline variables in the namespace.'

      field :namespace, Types::NamespaceType,
        authorize: :read_namespace,
        null: true, description: 'Namespace the settings belong to.'
    end
  end
end
