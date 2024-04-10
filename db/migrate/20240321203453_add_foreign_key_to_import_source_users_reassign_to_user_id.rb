# frozen_string_literal: true

class AddForeignKeyToImportSourceUsersReassignToUserId < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '16.11'

  TABLE = :import_source_users
  INDEX_NAME = 'index_import_source_users_on_reassign_to_user_id'

  def up
    add_concurrent_index TABLE, :reassign_to_user_id, name: INDEX_NAME
    add_concurrent_foreign_key TABLE, :users, column: :reassign_to_user_id, on_delete: :nullify
  end

  def down
    remove_concurrent_index_by_name TABLE, name: INDEX_NAME

    with_lock_retries do
      remove_foreign_key TABLE, column: :reassign_to_user_id
    end
  end
end
