# frozen_string_literal: true

class DropIndexSbomComponentsOnComponentTypeNameAndPurlType < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.5'

  INDEX_NAME = 'index_sbom_components_on_component_type_name_and_purl_type'

  def up
    remove_concurrent_index_by_name :sbom_components, INDEX_NAME
  end

  def down
    add_concurrent_index :sbom_components, [:component_type_name, :purl_type], unique: true, name: INDEX_NAME
  end
end
