# frozen_string_literal: true

class AddBulkImportBatchTrackersProjectIdTrigger < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  def up
    install_sharding_key_assignment_trigger(
      table: :bulk_import_batch_trackers,
      sharding_key: :project_id,
      parent_table: :bulk_import_trackers,
      parent_sharding_key: :project_id,
      foreign_key: :tracker_id
    )
  end

  def down
    remove_sharding_key_assignment_trigger(
      table: :bulk_import_batch_trackers,
      sharding_key: :project_id,
      parent_table: :bulk_import_trackers,
      parent_sharding_key: :project_id,
      foreign_key: :tracker_id
    )
  end
end
