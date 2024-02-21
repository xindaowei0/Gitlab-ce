# frozen_string_literal: true

module Ci
  module Catalog
    module Resources
      module Components
        # This class represents a CI/CD Catalog resource component usage.
        # The table is used to track when a component is included in a pipeline.
        class Usage < ::ApplicationRecord
          self.table_name = 'catalog_resource_component_usages'

          belongs_to :component, class_name: 'Ci::Catalog::Resources::Component', inverse_of: :usages
          belongs_to :catalog_resource, class_name: 'Ci::Catalog::Resource', inverse_of: :component_usages
          belongs_to :project, inverse_of: :ci_component_usages
          belongs_to :user, inverse_of: :ci_component_usages

          validates :component, :catalog_resource, :project, :user, presence: true
        end
      end
    end
  end
end
