# frozen_string_literal: true

class AddUniqueIndexToImportSourceUsersForSourceUserInImportSources < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '16.11'

  INDEX_NAME = 'unique_import_source_users_source_identifier_and_import_source'
  COLUMNS = %i[source_user_identifier namespace_id source_hostname import_type]

  def up
    add_concurrent_index :import_source_users, COLUMNS, unique: true, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :import_source_users, INDEX_NAME
  end
end
