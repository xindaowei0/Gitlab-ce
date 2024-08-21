# frozen_string_literal: true

class AddUniqueIndexToImportMemberPlaceholderReferences < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.4'

  INDEX_NAME = 'idx_import_source_user_memberships_on_source_user_group_project'

  def up
    add_concurrent_index :import_placeholder_memberships, [:source_user_id, :group_id, :project_id],
      name: INDEX_NAME,
      unique: true
  end

  def down
    remove_concurrent_index_by_name :import_placeholder_memberships, INDEX_NAME
  end
end
