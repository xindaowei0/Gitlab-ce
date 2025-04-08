# frozen_string_literal: true

class AddNamespaceIdToSentNotifications < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    add_column :sent_notifications, :namespace_id, :bigint # rubocop:disable Migration/PreventAddingColumns -- Sharding key is a permitted exception
  end
end
