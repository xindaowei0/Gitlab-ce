# frozen_string_literal: true

class RemoveStateChangedAtPipelineIdColumn < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  INDEX_NAME = 'index_vulnerability_state_transitions_on_pipeline_id'

  def up
    remove_column :vulnerability_state_transitions, :state_changed_at_pipeline_id
  end

  def down
    add_column :vulnerability_state_transitions, :state_changed_at_pipeline_id, :bigint
    add_concurrent_index :vulnerability_state_transitions, :state_changed_at_pipeline_id, name: INDEX_NAME
  end
end
