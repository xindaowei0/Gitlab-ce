# frozen_string_literal: true

class AddWorkItemParentLinksIdToEpicIssues < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  disable_ddl_transaction!
  INDEX_NAME = 'index_unique_parent_link_id_on_epic_issues'

  def up
    add_column :epic_issues, :work_item_parent_link_id, :bigint, on_delete: :cascade
    add_concurrent_index :epic_issues, :work_item_parent_link_id, unique: true, name: INDEX_NAME
    add_concurrent_foreign_key(:epic_issues, :work_item_parent_links, column: :work_item_parent_link_id, validate: true)
  end

  def down
    remove_column :epic_issues, :work_item_parent_link_id, if_exists: true
  end
end
