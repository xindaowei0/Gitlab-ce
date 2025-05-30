# frozen_string_literal: true

class AddSentNotificationsNamespaceIdNotValidFk < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_concurrent_foreign_key :sent_notifications,
      :namespaces,
      column: :namespace_id,
      target_column: :id,
      reverse_lock_order: true,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :sent_notifications, column: :namespace_id
    end
  end
end
