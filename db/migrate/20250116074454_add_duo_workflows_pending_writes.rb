# frozen_string_literal: true

class AddDuoWorkflowsPendingWrites < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.9'

  def up
    with_lock_retries do
      add_column :duo_workflows_checkpoints, :pending_writes, :text
    end

    add_text_limit :duo_workflows_checkpoints, :pending_writes, 10000
  end

  def down
    with_lock_retries do
      remove_column :duo_workflows_checkpoints, :pending_writes
    end
  end
end
