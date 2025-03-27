# frozen_string_literal: true

class AddForeignKeyToPackagesComposerPackagesProjectId < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  TABLE_NAME = :packages_composer_packages_tables

  def up
    add_concurrent_foreign_key TABLE_NAME, :projects, column: :project_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key TABLE_NAME, column: :project_id
    end
  end
end
