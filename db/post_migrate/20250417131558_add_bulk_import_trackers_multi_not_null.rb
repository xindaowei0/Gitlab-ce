# frozen_string_literal: true

class AddBulkImportTrackersMultiNotNull < Gitlab::Database::Migration[2.2]
  milestone '18.0'
  disable_ddl_transaction!

  def up
    add_multi_column_not_null_constraint(:bulk_import_trackers, :namespace_id, :project_id, :organization_id)
  end

  def down
    remove_multi_column_not_null_constraint(:bulk_import_trackers, :namespace_id, :project_id, :organization_id)
  end
end
