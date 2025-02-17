# frozen_string_literal: true

class RemoveWorkspaceMaxHoursBeforeTerminationColumn < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    remove_column :workspaces, :max_hours_before_termination
  end

  def down
    add_column :workspaces, :max_hours_before_termination, null: false, default: 8760
  end
end
