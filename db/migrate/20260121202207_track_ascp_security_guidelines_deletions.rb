# frozen_string_literal: true

class TrackAscpSecurityGuidelinesDeletions < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  milestone '18.9'

  def up
    track_record_deletions(:ascp_security_guidelines)
  end

  def down
    untrack_record_deletions(:ascp_security_guidelines)
  end
end
