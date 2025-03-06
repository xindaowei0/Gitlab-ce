# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class UpdatePackageNameInPmAffectedPackages < BatchedMigrationJob
      operation_name :normalize_package_name_when_purl_type_is_pypi
      scope_to ->(relation) { relation.where(purl_type: 8) } # 8 - pypi
      feature_category :dependency_management

      PYPI_REGEX = /[-_\.]+/

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |affected_package|
            affected_package.update!(package_name: normalize_name(affected_package.package_name))
          end
        end
      end

      def normalize_name(name)
        name.downcase.gsub(PYPI_REGEX, '-')
      end
    end
  end
end
