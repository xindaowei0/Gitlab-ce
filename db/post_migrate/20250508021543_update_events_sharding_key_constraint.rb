# frozen_string_literal: true

class UpdateEventsShardingKeyConstraint < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  TABLE_NAME = :events
  OLD_CONSTRAINT_NAME = :check_events_sharding_key_is_not_null
  NEW_CONSTRAINT_NAME = :check_events_project_or_group_not_null

  disable_ddl_transaction!

  def up
    remove_check_constraint(TABLE_NAME, OLD_CONSTRAINT_NAME)
    add_multi_column_not_null_constraint(
      TABLE_NAME,
      :project_id,
      :group_id,
      operator: '>=',
      limit: 1,
      constraint_name: NEW_CONSTRAINT_NAME,
      validate: true
    )
  end

  def down
    remove_check_constraint(TABLE_NAME, NEW_CONSTRAINT_NAME)
    add_check_constraint(
      TABLE_NAME,
      '(group_id IS NOT NULL OR project_id IS NOT NULL OR personal_namespace_id IS NOT NULL)',
      OLD_CONSTRAINT_NAME,
      validate: true
    )
  end
end
