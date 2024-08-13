# frozen_string_literal: true

class DropIndexOnComponentVersionsByComponentId < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  def change
    remove_concurrent_index_by_name :sbom_component_versions, 'index_sbom_component_versions_on_component_id'
  end
end
