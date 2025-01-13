# frozen_string_literal: true

class AddDefaultValueToMaxHoursBeforeTerminationColumn < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    change_column_default :workspaces, :max_hours_before_termination, from: nil, to: 8760
  end
end
