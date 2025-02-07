# frozen_string_literal: true

module Types
  module WorkItems
    module Views
      # rubocop: disable Graphql/AuthorizeTypes -- Authorization is done in the parent type
      class MutationParamType < BaseObject
        graphql_name "WorkItemMutationParams"
        description "Input parameters for a mutation"

        field :widget_key_path, String, description: "Key path of the widget."
        field :value, ::Types::WorkItems::Views::MutationParams::ValueUnion,
          null: false, description: "Value to provide"
      end
      # rubocop: enable Graphql/AuthorizeTypes
    end
  end
end
