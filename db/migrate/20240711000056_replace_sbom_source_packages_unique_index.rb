# frozen_string_literal: true

class ReplaceSbomSourcePackagesUniqueIndex < Gitlab::Database::Migration[2.2]
  REMOVED_INDEX_NAME = "index_sbom_source_packages_on_source_type_and_source"
  ADDED_INDEX_NAME = "index_sbom_source_packages_on_source_type_and_source_and_org_id"

  disable_ddl_transaction!

  milestone '17.2'

  def up
    add_concurrent_index :sbom_source_packages, %i[name purl_type organization_id], unique: true, name: ADDED_INDEX_NAME
    remove_concurrent_index_by_name :sbom_source_packages, name: REMOVED_INDEX_NAME
  end

  def down
    # no-op
    # As mentioned here after introducing the unique index in up
    # this migration will not be reversible, if we need to go back to the old state
    # we need to do the following step
    # 1. Delete all the source packages which does not belong
    # to organization_id: 1 e.g. SbomSourcePackage.where.not(organization_id: 1).delete_all
    # 2. add_concurrent_index :sbom_source_packages, %i[name purl_type], unique: true, name: REMOVED_INDEX_NAME
    #   remove_concurrent_index_by_name :sbom_source_packages, name: ADDED_INDEX_NAME
  end
end
