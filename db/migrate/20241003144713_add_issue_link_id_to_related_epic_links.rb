# frozen_string_literal: true

class AddIssueLinkIdToRelatedEpicLinks < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  disable_ddl_transaction!
  INDEX_NAME = 'index_unique_issue_link_id_on_related_epic_links'

  def up
    add_column :related_epic_links, :issue_link_id, :bigint, on_delete: :cascade
    add_concurrent_index :related_epic_links, :issue_link_id, unique: true, name: INDEX_NAME
    add_concurrent_foreign_key(:related_epic_links, :issue_links, column: :issue_link_id,
      validate: true)
  end

  def down
    remove_column :related_epic_links, :issue_link_id, if_exists: true
  end
end
