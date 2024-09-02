# frozen_string_literal: true

module Types
  module Ci
    module Catalog
      module Resources
        module Components
          # rubocop: disable Graphql/AuthorizeTypes -- Authorization handled by ProjectsUsingCiComponentsResolver
          class ComponentsUsageType < BaseObject
            graphql_name 'CiComponentUsage'
            description 'Represents a CI component used by a project'

            field :name, GraphQL::Types::String, null: false, description: 'Name of the CI component.'
          end
          # rubocop: enable Graphql/AuthorizeTypes
        end
      end
    end
  end
end
