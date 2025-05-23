# frozen_string_literal: true

class QueueFixVulnerabilitiesTransitionsOnInstance < Gitlab::Database::Migration[2.3]
  MIGRATION = 'FixVulnerabilitiesTransitionedFromDismissedToResolved'
  milestone '18.1'
  restrict_gitlab_migration gitlab_schema: :gitlab_sec

  def up
    queue_batched_background_migration(
      MIGRATION,
      :vulnerability_reads,
      :vulnerability_id,
      'instance'
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :vulnerability_reads, :vulnerability_id, ['instance'])
  end
end
