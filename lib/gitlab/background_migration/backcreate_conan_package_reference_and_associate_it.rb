# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class BackcreateConanPackageReferenceAndAssociateIt < BatchedMigrationJob
      operation_name :backcreate_conan_package_reference_and_associate_it
      scope_to ->(relation) { relation.where(package_reference_id: nil).where.not(conan_package_reference: nil) }
      feature_category :package_registry

      class PackageFile < ::ApplicationRecord
        self.table_name = 'packages_package_files'
      end

      class ConanPackageReference < ::ApplicationRecord
        include ShaAttribute

        self.table_name = 'packages_conan_package_references'
        sha_attribute :reference
      end

      class ConanFileMetadata < ::ApplicationRecord
        self.table_name = 'packages_conan_file_metadata'
      end

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |metadata_file|
            package_file = PackageFile.find(metadata_file.package_file_id)

            package_reference = ConanPackageReference.new(
              package_id: package_file.package_id,
              project_id: package_file.project_id,
              reference: metadata_file.conan_package_reference
            )
            result = ConanPackageReference.upsert(package_reference.attributes.compact,
              unique_by: %i[package_id reference])
            package_reference_id = result[0]['id']

            metadata_file.update(package_reference_id: package_reference_id)
          end
        end
      end
    end
  end
end
