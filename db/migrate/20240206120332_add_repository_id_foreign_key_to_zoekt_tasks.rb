# frozen_string_literal: true

class AddRepositoryIdForeignKeyToZoektTasks < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers

  disable_ddl_transaction!
  milestone '16.10'

  def up
    add_concurrent_partitioned_foreign_key :zoekt_tasks,
      :zoekt_repositories,
      column: :zoekt_repository_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :zoekt_tasks, column: :zoekt_repository_id
    end
  end
end
