# frozen_string_literal: true

class CleanupRecordsWithNullProjectIdsFromWorkflows < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.2'

  BATCH_SIZE = 1000

  class Workflow < MigrationRecord
    include EachBatch

    self.table_name = 'duo_workflows_workflows'
  end

  def up
    # no-op - this migration is required to allow a rollback of `RemoveNotNullConstraintFromWorkflowsProjectId`
  end

  def down
    Workflow.each_batch(of: BATCH_SIZE) do |relation|
      relation.
        where('project_id IS NULL').
        delete_all
    end
  end
end
