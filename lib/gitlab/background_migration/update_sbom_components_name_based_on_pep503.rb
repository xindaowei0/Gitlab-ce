# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class UpdateSbomComponentsNameBasedOnPep503 < BatchedMigrationJob
      operation_name :update_component_name_based_on_pep_503
      scope_to ->(relation) { relation.where(purl_type: 8).where("name LIKE ?", "%.%") }
      feature_category :software_composition_analysis

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |component|
            component.update!(name: normalized_name(component.name))
          end
        end
      end

      private

      def normalized_name(name)
        name.gsub(Sbom::PackageUrl::Normalizer::PYPI_REGEX, '-')
      end
    end
  end
end
