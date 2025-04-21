# frozen_string_literal: true

class CreateDuoWorkflowCheckpointBlobsCheckpointForeignKey < Gitlab::Database::Migration[2.2]
  milestone '18.0'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :duo_workflows_checkpoint_blobs,
      :duo_workflows_checkpoints,
      column: :workflow_checkpoint_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :duo_workflows_checkpoint_blobs, column: :workflow_checkpoint_id
    end
  end
end
