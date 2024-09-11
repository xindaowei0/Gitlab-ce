# frozen_string_literal: true

class AddIndexOnProjectIdStatusToPackagesNpmMetadataCaches < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.4'

  INDEX_NAME = :index_packages_npm_metadata_caches_on_project_id_status

  def up
    add_concurrent_index :packages_npm_metadata_caches, [:project_id, :status], name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :packages_npm_metadata_caches, INDEX_NAME
  end
end
