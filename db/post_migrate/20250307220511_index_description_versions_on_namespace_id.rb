# frozen_string_literal: true

class IndexDescriptionVersionsOnNamespaceId < Gitlab::Database::Migration[2.2]
  INDEX_NAME = 'idx_description_versions_on_namespace_id'

  disable_ddl_transaction!
  milestone '17.10'

  def up
    add_concurrent_index :description_versions, # rubocop:disable Migration/PreventIndexCreation -- Sharding key is an exception
      :namespace_id,
      name: INDEX_NAME
  end

  def down
    remove_concurrent_index :description_versions, :namespace_id, name: INDEX_NAME
  end
end
