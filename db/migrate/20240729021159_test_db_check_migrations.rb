# frozen_string_literal: true

class TestDbCheckMigrations < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  disable_ddl_transaction!

  def up
    add_concurrent_index :ci_instance_variables, [:variable_type], name: :test_db_check_migrations_idx
  end

  def down
    remove_concurrent_index_by_name :ci_instance_variables, :test_db_check_migrations_idx
  end
end
