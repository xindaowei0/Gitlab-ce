# frozen_string_literal: true

class AddUniqueIndexToImportMemberPlaceholderReferences < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.4'

  INDEX_NAME = 'index_import_member_placeholder_refs_source_user_group_project'

  def up
    add_concurrent_index :import_member_placeholder_references, [:source_user_id, :group_id, :project_id],
      name: INDEX_NAME,
      unique: true
  end

  def down
    remove_concurrent_index_by_name :import_member_placeholder_references, INDEX_NAME
  end
end
