# frozen_string_literal: true

class AddWorkspaceDelayedTerminationConstraints < Gitlab::Database::Migration[2.2]
  milestone "17.5"
  disable_ddl_transaction!

  TABLE_NAME = :workspaces_agent_configs

  def constraint_name
    check_constraint_name TABLE_NAME,
      "max_running_hours_before_stop and max_stopped_hours_before_termination", "max_total_size_1_year"
  end

  def up
    add_check_constraint TABLE_NAME,
      "(max_running_hours_before_stop + max_stopped_hours_before_termination) <= 8760",
      constraint_name
  end

  def down
    remove_check_constraint TABLE_NAME, constraint_name
  end
end
