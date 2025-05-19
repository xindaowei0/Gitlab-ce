# frozen_string_literal: true

class AddVersionToUserAddOnAssignmentsHistory < ClickHouse::Migration
  def up
    execute <<~SQL
      CREATE TABLE IF NOT EXISTS user_add_on_assignments_history_new
      (
        assignment_id UInt64,
        namespace_path String DEFAULT '0/',
        user_id UInt64,
        purchase_id UInt64,
        add_on_name String,
        assigned_at DateTime64(6, 'UTC'),
        revoked_at Nullable(DateTime64(6, 'UTC')),
        version UInt32 DEFAULT 1
      )
      ENGINE = ReplacingMergeTree(version)
      PARTITION BY toYear(assigned_at)
      ORDER BY (namespace_path, assigned_at, user_id)
    SQL

    execute <<~SQL
      INSERT INTO user_add_on_assignments_history_new
      SELECT
        assignment_id,
        namespace_path,
        user_id,
        purchase_id,
        add_on_name,
        assigned_at,
        revoked_at,
        1 as version
      FROM user_add_on_assignments_history
    SQL

    execute <<~SQL
      EXCHANGE TABLES user_add_on_assignments_history AND user_add_on_assignments_history_new
    SQL

    execute <<~SQL
      DROP TABLE IF EXISTS user_add_on_assignments_history_new
    SQL
  end

  def down
    execute <<~SQL
      CREATE TABLE IF NOT EXISTS user_add_on_assignments_history_old
      (
        assignment_id UInt64,
        namespace_path String DEFAULT '0/',
        user_id UInt64,
        purchase_id UInt64,
        add_on_name String,
        assigned_at DateTime64(6, 'UTC'),
        revoked_at Nullable(DateTime64(6, 'UTC'))
      )
      ENGINE = ReplacingMergeTree(assignment_id)
      PARTITION BY toYear(assigned_at)
      ORDER BY (namespace_path, assigned_at, user_id)
    SQL

    execute <<~SQL
      INSERT INTO user_add_on_assignments_history_old
      SELECT
        assignment_id,
        namespace_path,
        user_id,
        purchase_id,
        add_on_name,
        assigned_at,
        revoked_at,
        1 as version
      FROM user_add_on_assignments_history
    SQL

    execute <<~SQL
      EXCHANGE TABLES user_add_on_assignments_history AND user_add_on_assignments_history_old
    SQL

    execute <<~SQL
      DROP TABLE IF EXISTS user_add_on_assignments_history_old
    SQL
  end
end
