# frozen_string_literal: true

class AddMinimumPauseMsConstraintToBatchedBackgroundMigrations < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  TABLE_NAME_1 = :batched_background_migration_jobs
  TABLE_NAME_2 = :batched_background_migrations
  CONSTRAINT_NAME = :check_minimum_pause_ms
  MINIMUM_PAUSE_MS = 100

  def up
    add_check_constraint(
      TABLE_NAME_1,
      "pause_ms >= #{MINIMUM_PAUSE_MS}",
      check_constraint_name(TABLE_NAME_1, CONSTRAINT_NAME, 'not_null')
    )

    add_check_constraint(
      TABLE_NAME_2,
      "pause_ms >= #{MINIMUM_PAUSE_MS}",
      check_constraint_name(TABLE_NAME_2, CONSTRAINT_NAME, 'not_null')
    )
  end

  def down
    remove_check_constraint(
      TABLE_NAME_1,
      check_constraint_name(TABLE_NAME_1, CONSTRAINT_NAME, 'not_null')
    )

    remove_check_constraint(
      TABLE_NAME_2,
      check_constraint_name(TABLE_NAME_2, CONSTRAINT_NAME, 'not_null')
    )
  end
end
