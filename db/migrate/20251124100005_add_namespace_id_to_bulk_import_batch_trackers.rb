# frozen_string_literal: true

class AddNamespaceIdToBulkImportBatchTrackers < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  def change
    add_column :bulk_import_batch_trackers, :namespace_id, :bigint
  end
end
