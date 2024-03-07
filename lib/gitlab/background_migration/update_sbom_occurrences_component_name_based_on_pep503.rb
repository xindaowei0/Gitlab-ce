# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class UpdateSbomOccurrencesComponentNameBasedOnPep503 < BatchedMigrationJob
      operation_name :update_occurrence_component_name_based_on_pep_503
      feature_category :software_composition_analysis

      def perform
        each_sub_batch do |sub_batch|
          occurrences = sub_batch
            .joins("INNER JOIN sbom_components ON sbom_occurrences.component_id = sbom_components.id")
            .where("sbom_components.purl_type = 8 AND sbom_occurrences.component_name LIKE '%.%'")
          occurrences.each do |occurrence|
            occurrence.update!(component_name: normalized_name(occurrence.component_name))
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
