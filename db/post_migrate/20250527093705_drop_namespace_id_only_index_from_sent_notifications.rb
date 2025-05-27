# frozen_string_literal: true

class DropNamespaceIdOnlyIndexFromSentNotifications < Gitlab::Database::Migration[2.3]
  INDEX_NAME = 'index_sent_notifications_on_namespace_id'

  disable_ddl_transaction!
  milestone '18.1'

  def up
    # Only created async in .com, but method won't fail in envs where the index was not created yet, just log.
    remove_concurrent_index_by_name :sent_notifications, INDEX_NAME
  end

  def down
    # no-op
    # We only created this index in .com before realizing we also need to index the id column
  end
end
