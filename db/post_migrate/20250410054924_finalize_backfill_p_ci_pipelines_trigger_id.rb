# frozen_string_literal: true

class FinalizeBackfillPCiPipelinesTriggerId < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  TABLE = :ci_trigger_requests
  MIGRATION = 'BackfillPCiPipelinesTriggerId'
  PRIMARY_KEY = :id

  def up
    ensure_batched_background_migration_is_finished(
      job_class_name: MIGRATION,
      table_name: TABLE,
      column_name: PRIMARY_KEY,
      job_arguments: []
    )
  end

  def down
    # no-op
  end
end
