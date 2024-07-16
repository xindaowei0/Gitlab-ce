# frozen_string_literal: true

class AddGroupIdToEpicMetrics < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def change
    add_column :epic_metrics, :group_id, :bigint
  end
end
