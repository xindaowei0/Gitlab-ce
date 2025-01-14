# frozen_string_literal: true

class AddIndexReassignToImportSourceUserPlaceholderReferences < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  INDEX_NAME = 'idx_import_source_user_placeholder_references_on_user_model_id'

  def up
    add_concurrent_index :import_source_user_placeholder_references, [:source_user_id, :model, :id], name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :import_source_user_placeholder_references, INDEX_NAME
  end
end
