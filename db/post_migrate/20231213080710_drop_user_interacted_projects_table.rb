# frozen_string_literal: true

class DropUserInteractedProjectsTable < Gitlab::Database::Migration[2.2]
  milestone '16.9'

  disable_ddl_transaction!

  TABLE_NAME = 'user_interacted_projects'
  INDEX_NAME = 'index_user_interacted_projects_on_user_id'
  PRIMARY_KEY_CONSTRAINT = 'user_interacted_projects_pkey'

  def up
    execute "ALTER TABLE ONLY #{TABLE_NAME} DROP CONSTRAINT IF EXISTS #{PRIMARY_KEY_CONSTRAINT}"

    remove_concurrent_index_by_name TABLE_NAME, INDEX_NAME
    drop_table :user_interacted_projects
  end

  def down
    create_table :user_interacted_projects, id: false do |t|
      t.integer :user_id, null: false
      t.integer :project_id, null: false
      t.index :user_id, name: INDEX_NAME
    end

    execute "ALTER TABLE #{TABLE_NAME} ADD CONSTRAINT #{PRIMARY_KEY_CONSTRAINT} PRIMARY KEY (project_id, user_id)"
  end
end
