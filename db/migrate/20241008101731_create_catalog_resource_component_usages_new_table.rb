# frozen_string_literal: true

class CreateCatalogResourceComponentUsagesNewTable < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  enable_lock_retries!

  CATALOG_RESOURCE_INDEX_NAME = 'idx_component_usages_new_on_catalog_resource_id'
  UNIQUE_INDEX_NAME = 'idx_component_usages_on_component_used_by_project_and_component'
  PROJECT_INDEX_NAME = 'idx_p_catalog_resource_component_usages_new_on_project_id'

  def up
    options = {
      primary_key: [:component_id, :used_by_project_id, :used_date],
      options: 'PARTITION BY RANGE (used_date)',
      if_not_exists: true
    }

    create_table(:p_catalog_resource_component_usages_new, **options) do |t|
      t.bigint :component_id, null: false
      t.bigint :catalog_resource_id, null: false
      t.bigint :project_id, null: false
      t.bigint :used_by_project_id, null: false
      t.date :used_date, null: false

      t.index :catalog_resource_id, name: CATALOG_RESOURCE_INDEX_NAME
      t.index [:component_id, :used_by_project_id, :used_date], unique: true, name: UNIQUE_INDEX_NAME
      t.index :project_id, name: PROJECT_INDEX_NAME
    end
  end

  def down
    drop_table :p_catalog_resources_component_usages_new
  end
end
