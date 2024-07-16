# frozen_string_literal: true

class AddEpicMetricsGroupIdTrigger < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def up
    install_sharding_key_assignment_trigger(
      table: :epic_metrics,
      sharding_key: :group_id,
      parent_table: :epics,
      parent_sharding_key: :group_id,
      foreign_key: :epic_id
    )
  end

  def down
    remove_sharding_key_assignment_trigger(
      table: :epic_metrics,
      sharding_key: :group_id,
      parent_table: :epics,
      parent_sharding_key: :group_id,
      foreign_key: :epic_id
    )
  end
end
