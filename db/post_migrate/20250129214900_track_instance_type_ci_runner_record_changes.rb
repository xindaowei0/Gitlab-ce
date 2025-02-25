# frozen_string_literal: true

class TrackInstanceTypeCiRunnerRecordChanges < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  milestone '17.10'

  def up
    track_record_deletions(:instance_type_ci_runners)
  end

  def down
    untrack_record_deletions(:instance_type_ci_runners)
  end
end
