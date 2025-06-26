# frozen_string_literal: true

class CleanupRecordsWithNullProjectIdsFromWorkflowsCheckpointWrites < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.2'

  BATCH_SIZE = 1000

  class WorkflowCheckPointWrite < MigrationRecord
    include EachBatch

    self.table_name = 'duo_workflows_checkpoint_writes'
  end

  def up
    # no-op - this migration is required to allow a rollback of `RemoveNotNullConstraintFromWorkflowsProjectId`
  end

  def down
    WorkflowCheckPointWrite.each_batch(of: BATCH_SIZE) do |relation|
      relation.
        where('project_id IS NULL').
        delete_all
    end
  end
end
