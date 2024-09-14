# frozen_string_literal: true

class AddWorkspaceDelayedTerminationFields < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  disable_ddl_transaction!

  def up
    with_lock_retries do
      add_column :workspaces, :actual_state_updated_at, :datetime_with_timezone, default: -> { 'NOW()' }, null: false,
        if_not_exists: true
      # Default to 1 day
      add_column :workspaces_agent_configs, :max_running_hours_before_stop, :smallint, default: 24, null: false,
        if_not_exists: true
      # Default to 1 month
      add_column :workspaces_agent_configs, :max_stopped_hours_before_termination, :smallint, default: 744, null: false,
        if_not_exists: true
    end
  end

  def down
    with_lock_retries do
      remove_column :workspaces, :actual_state_updated_at, if_exists: true
      remove_column :workspaces_agent_configs, :max_running_hours_before_stop, if_exists: true
      remove_column :workspaces_agent_configs, :max_stopped_hours_before_termination, if_exists: true
    end
  end
end
