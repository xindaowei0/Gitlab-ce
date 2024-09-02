# frozen_string_literal: true

module Types
  module Ci
    module Catalog
      module Resources
        module Components
          # rubocop: disable Graphql/AuthorizeTypes -- Authorization handled by ProjectsUsingCiComponentsResolver
          class ProjectsUsingComponentsType < BaseObject
            graphql_name 'ProjectsUsingCiComponents'
            description 'Represents a project using CI components'

            field :ci_components_used,
              Types::Ci::Catalog::Resources::Components::CiComponentsUsageType.connection_type,
              null: true, description: 'CI components used by the project.'

            field :full_path, GraphQL::Types::String, null: false, description: 'Full path of the project.'
          end
          # rubocop: enable Graphql/AuthorizeTypes
        end
      end
    end
  end
end
