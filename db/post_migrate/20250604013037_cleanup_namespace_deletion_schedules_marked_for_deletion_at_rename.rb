# frozen_string_literal: true

class CleanupNamespaceDeletionSchedulesMarkedForDeletionAtRename < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    cleanup_concurrent_column_rename(
      :namespace_deletion_schedules,
      :marked_for_deletion_at,
      :marked_for_deletion_on
    )
  end

  def down
    undo_cleanup_concurrent_column_rename(
      :namespace_deletion_schedules,
      :marked_for_deletion_at,
      :marked_for_deletion_on,
      batch_column_name: :namespace_id
    )
  end
end
