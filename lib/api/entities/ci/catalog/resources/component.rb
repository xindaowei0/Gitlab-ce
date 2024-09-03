# frozen_string_literal: true

module API
  module Entities
    module Ci
      module Catalog
        module Resources
          class Component < Grape::Entity
            expose :name, documentation: { type: 'string', example: 'component_name' }
            expose :spec,
              documentation: { type: 'hash', example: { 'inputs' => { 'website' => { 'default' => 'gitlab.com' } } } }
          end
        end
      end
    end
  end
end
