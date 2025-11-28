# frozen_string_literal: true

class RemoveTmpIndexBulkImportBatchTrackersOnIdWhereNull < Gitlab::Database::Migration[2.3]
  milestone '18.7'
  disable_ddl_transaction!

  INDEX_NAME = 'tmp_idx_bulk_import_batch_trackers_on_id_where_null'

  def up
    remove_concurrent_index_by_name :bulk_import_batch_trackers, INDEX_NAME
  end

  def down
    add_concurrent_index(
      :bulk_import_batch_trackers,
      :id,
      where: 'project_id IS NULL AND namespace_id IS NULL AND organization_id IS NULL',
      name: INDEX_NAME
    )
  end
end
