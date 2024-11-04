# frozen_string_literal: true

class CreateSubscriptionAddOnAssignmentsHistory < ClickHouse::Migration
  def up
    execute <<~SQL
      CREATE TABLE IF NOT EXISTS subscription_add_on_assignments_history
      (
        namespace_path String DEFAULT '0/',
        assignment_id UInt64,
        user_id UInt64,
        purchase_id UInt64,
        add_on_name String,
        assigned_at DateTime64(6, 'UTC'),
        revoked_at Nullable(DateTime64(6, 'UTC'))
      )
      ENGINE = ReplacingMergeTree(assignment_id)
      PARTITION BY toYear(assigned_at)
      ORDER BY (namespace_path, user_id, assigned_at)
    SQL
  end

  def down
    execute <<~SQL
      DROP TABLE IF EXISTS subscription_add_on_assignments_history
    SQL
  end
end
