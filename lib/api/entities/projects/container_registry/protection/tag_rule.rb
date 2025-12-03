# frozen_string_literal: true

module API
  module Entities
    module Projects
      module ContainerRegistry
        module Protection
          class TagRule < Grape::Entity
            expose :id, documentation: { type: 'integer', example: 1 }
            expose :project_id, documentation: { type: 'integer', example: 123 }
            expose :tag_name_pattern, documentation: { type: 'string', example: 'v*-release' }
            expose :minimum_access_level_for_push, documentation: { type: 'string', example: 'maintainer' }
            expose :minimum_access_level_for_delete, documentation: { type: 'string', example: 'maintainer' }
          end
        end
      end
    end
  end
end
