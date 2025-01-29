# frozen_string_literal: true

class AddCiRunningBuildsRunnerIdFkConstraint < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  SOURCE_TABLE_NAME = :ci_running_builds
  TARGET_TABLE_NAME = :ci_runners_e59bb2812d
  COLUMN_NAME = %i[runner_id runner_type].freeze
  TARGET_COLUMN_NAME = %i[id runner_type].freeze

  def up
    add_concurrent_foreign_key SOURCE_TABLE_NAME, TARGET_TABLE_NAME,
      name: constraint_name, column: COLUMN_NAME, target_column: TARGET_COLUMN_NAME, on_delete: :cascade
  end

  def down
    remove_foreign_key_if_exists SOURCE_TABLE_NAME, TARGET_TABLE, name: constraint_name
  end

  private

  def constraint_name
    check_constraint_name(SOURCE_TABLE_NAME, COLUMN_NAME, TARGET_TABLE_NAME)
  end
end
