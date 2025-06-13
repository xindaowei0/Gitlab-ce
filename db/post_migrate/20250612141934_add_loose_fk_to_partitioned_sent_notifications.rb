# frozen_string_literal: true

class AddLooseFkToPartitionedSentNotifications < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  milestone '18.1'

  def up
    track_record_deletions_override_table_name(:sent_notifications_7abbf02cb6)
  end

  def down
    untrack_record_deletions(:sent_notifications_7abbf02cb6)
  end
end
