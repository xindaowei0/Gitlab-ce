# frozen_string_literal: true

class IndexBulkImportBatchTrackersOnOrganizationId < Gitlab::Database::Migration[2.3]
  milestone '18.7'
  disable_ddl_transaction!

  INDEX_NAME = 'index_bulk_import_batch_trackers_on_organization_id'

  def up
    add_concurrent_index :bulk_import_batch_trackers, :organization_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :bulk_import_batch_trackers, INDEX_NAME
  end
end
