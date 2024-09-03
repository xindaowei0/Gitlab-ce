# frozen_string_literal: true

module API
  module Entities
    module Ci
      module Catalog
        module Resources
          class Version < Grape::Entity
            expose :name, documentation: { type: 'string', example: '1.0.0' }
            expose :components,
              using: Entities::Ci::Catalog::Resources::Component,
              documentation: { type: 'array', desc: 'Components of the version' }
          end
        end
      end
    end
  end
end
