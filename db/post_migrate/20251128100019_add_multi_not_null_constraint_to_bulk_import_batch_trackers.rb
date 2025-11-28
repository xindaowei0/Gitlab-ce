# frozen_string_literal: true

class AddMultiNotNullConstraintToBulkImportBatchTrackers < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  disable_ddl_transaction!

  def up
    add_multi_column_not_null_constraint(:bulk_import_batch_trackers, :namespace_id, :project_id, :organization_id)
  end

  def down
    remove_multi_column_not_null_constraint(:bulk_import_batch_trackers, :namespace_id, :project_id, :organization_id)
  end
end
