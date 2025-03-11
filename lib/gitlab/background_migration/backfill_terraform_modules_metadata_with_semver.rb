# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillTerraformModulesMetadataWithSemver < BatchedMigrationJob
      TERRAFORM_MODULE_PACKAGE_TYPE = 12

      operation_name :backfill_terraform_modules_metadata_with_semver
      feature_category :package_registry

      class ModuleMetadatum < ::ApplicationRecord
        self.table_name = 'packages_terraform_module_metadata'

        validates :semver_major, :semver_minor, :semver_patch, numericality: { only_integer: true, less_than: 2**31 }
      end

      scope_to ->(relation) {
        relation
          .joins(<<~SQL.squish)
            LEFT OUTER JOIN packages_terraform_module_metadata
            ON packages_terraform_module_metadata.package_id = packages_packages.id
          SQL
          .where(packages_terraform_module_metadata: { package_id: nil })
          .or(ModuleMetadatum.where(semver_major: nil))
          .where(package_type: TERRAFORM_MODULE_PACKAGE_TYPE)
      }

      def perform
        each_sub_batch do |sub_batch|
          metadata = sub_batch.filter_map do |package|
            semver = ::Gitlab::Regex.semver_regex.match(package.version)

            next unless semver

            ModuleMetadatum.new(
              package_id: package.id,
              project_id: package.project_id,
              fields: {},
              semver_major: semver[1].to_i,
              semver_minor: semver[2].to_i,
              semver_patch: semver[3].to_i,
              semver_prerelease: semver[4]
            ).then do |m|
              m.valid? && m.attributes.without('created_at', 'updated_at')
            end
          end

          ModuleMetadatum.upsert_all(
            metadata,
            update_only: %i[semver_major semver_minor semver_patch semver_prerelease],
            returning: false
          )
        end
      end
    end
  end
end
