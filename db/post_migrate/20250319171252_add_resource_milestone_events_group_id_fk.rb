# frozen_string_literal: true

class AddResourceMilestoneEventsGroupIdFk < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    add_concurrent_foreign_key :resource_iteration_events,
      :namespaces,
      column: :group_id,
      target_column: :id,
      reverse_lock_order: true
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :resource_iteration_events, column: :group_id
    end
  end
end
