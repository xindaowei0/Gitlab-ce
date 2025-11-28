# frozen_string_literal: true

class AddOrganizationIdToBulkImportBatchTrackers < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  def change
    add_column :bulk_import_batch_trackers, :organization_id, :bigint
  end
end
