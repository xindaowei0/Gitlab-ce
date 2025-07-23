# frozen_string_literal: true

class TrackSecurityFindingsDeletions < Gitlab::Database::Migration[2.3]
  milestone '18.3'
  disable_ddl_transaction!
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  def up
    track_record_deletions_override_table_name(:security_findings)
  end

  def down
    untrack_record_deletions(:security_findings)
  end
end
