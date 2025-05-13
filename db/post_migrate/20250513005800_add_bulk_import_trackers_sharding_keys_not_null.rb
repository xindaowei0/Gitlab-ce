# frozen_string_literal: true

class AddBulkImportTrackersShardingKeysNotNull < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  def up
    add_not_null_constraint :bulk_import_trackers, :project_id
    add_not_null_constraint :bulk_import_trackers, :namespace_id
    add_not_null_constraint :bulk_import_trackers, :organization_id
  end

  def down
    remove_not_null_constraint :bulk_import_trackers, :project_id
    remove_not_null_constraint :bulk_import_trackers, :namespace_id
    remove_not_null_constraint :bulk_import_trackers, :organization_id
  end
end
