# frozen_string_literal: true

class AddCreatedAtIndexToCiRunningBuilds < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  disable_ddl_transaction!

  INDEX_NAME = 'index_ci_running_builds_on_build_id_created_at_partition_id'

  def up
    add_concurrent_index(:ci_running_builds, [:build_id, :created_at, :partition_id], name: INDEX_NAME)
  end

  def down
    remove_concurrent_index_by_name(:ci_running_builds, INDEX_NAME)
  end
end
