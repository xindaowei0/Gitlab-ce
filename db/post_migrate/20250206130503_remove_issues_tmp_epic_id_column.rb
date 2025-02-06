# frozen_string_literal: true

class RemoveIssuesTmpEpicIdColumn < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  INDEX_NAME = "tmp_index_issues_on_tmp_epic_id"

  def up
    remove_column :issues, :tmp_epic_id, if_exists: true
  end

  def down
    add_column(:issues, :tmp_epic_id, if_not_exists: true)

    add_concurrent_index :issues, :tmp_epic_id, unique: true, name: INDEX_NAME
  end
end
