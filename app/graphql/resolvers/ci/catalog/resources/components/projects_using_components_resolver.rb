# frozen_string_literal: true

module Resolvers
  module Ci
    module Catalog
      module Resources
        module Components
          class ProjectsUsingComponentsResolver < BaseResolver
            type ::Types::Ci::Catalog::Resources::Components::ProjectsUsingComponentsType.connection_type, null: true

            argument :group_id, ::Types::GlobalIDType[Group],
              required: false,
              description: 'ID of the group to fetch projects from.'
          end
        end
      end
    end
  end
end
