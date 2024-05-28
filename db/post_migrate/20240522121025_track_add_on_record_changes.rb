# frozen_string_literal: true

class TrackAddOnRecordChanges < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  milestone '17.1'

  def up
    track_record_deletions(:subscription_add_ons)
  end

  def down
    untrack_record_deletions(:subscription_add_ons)
  end
end
