# frozen_string_literal: true

class RenameNamespaceDeletionSchedulesMarkedForDeletionAt < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    rename_column_concurrently(
      :namespace_deletion_schedules,
      :marked_for_deletion_at,
      :marked_for_deletion_on,
      batch_column_name: :namespace_id
    )
  end

  def down
    undo_rename_column_concurrently(
      :namespace_deletion_schedules,
      :marked_for_deletion_at,
      :marked_for_deletion_on,
      batch_column_name: :namespace_id
    )
  end
end
