# frozen_string_literal: true

class AddSyncIndexSentNotificationsOnNamespaceId < Gitlab::Database::Migration[2.3]
  INDEX_NAME = 'index_sent_notifications_on_namespace_id'

  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_concurrent_index :sent_notifications, :namespace_id, name: INDEX_NAME # rubocop:disable Migration/PreventIndexCreation -- Sharding key is an exception
  end

  def down
    remove_concurrent_index_by_name :sent_notifications, INDEX_NAME
  end
end
