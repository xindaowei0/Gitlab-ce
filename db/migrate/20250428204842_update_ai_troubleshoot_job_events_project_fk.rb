# frozen_string_literal: true

class UpdateAiTroubleshootJobEventsProjectFk < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers

  disable_ddl_transaction!
  milestone '18.0'

  def up
    if foreign_key_exists?(:ai_troubleshoot_job_events, :projects, column: :project_id)
      remove_foreign_key :ai_troubleshoot_job_events, column: :project_id
    end

    add_concurrent_partitioned_foreign_key :ai_troubleshoot_job_events, :projects, column: :project_id,
      on_delete: :cascade
  end

  def down
    if foreign_key_exists?(:ai_troubleshoot_job_events, :projects, column: :project_id)
      remove_foreign_key :ai_troubleshoot_job_events, column: :project_id
    end

    add_concurrent_partitioned_foreign_key :ai_troubleshoot_job_events, :projects, column: :project_id, on_delete: nil
  end
end
