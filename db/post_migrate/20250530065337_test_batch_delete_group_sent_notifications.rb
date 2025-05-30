# frozen_string_literal: true

class TestBatchDeleteGroupSentNotifications < Gitlab::Database::Migration[2.3]
  BATCH_SIZE = 1000
  NAMESPACE_ID = 15846663 # namespace with millions of associates records already

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '18.1'

  def up
    sent_notifications = define_batchable_model(:sent_notifications, connection: connection)

    sent_notifications.where(namespace_id: NAMESPACE_ID).each_batch(of: BATCH_SIZE) do |relation|
      relation.delete_all
    end
  end

  def down
    # no-op
  end
end
