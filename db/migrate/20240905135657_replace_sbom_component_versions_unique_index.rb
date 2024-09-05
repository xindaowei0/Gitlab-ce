# frozen_string_literal: true

class ReplaceSbomComponentVersionsUniqueIndex < Gitlab::Database::Migration[2.2]
  ADDED_INDEX_NAME = "idx_sbom_component_versions_on_component_id_version_and_org_id"

  disable_ddl_transaction!

  milestone '17.4'

  def up
    add_concurrent_index :sbom_component_versions, %i[component_id version organization_id], unique: true,
      name: ADDED_INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :sbom_component_versions, name: ADDED_INDEX_NAME
  end
end
