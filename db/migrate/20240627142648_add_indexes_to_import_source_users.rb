# frozen_string_literal: true

class AddIndexesToImportSourceUsers < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.2'

  STATUS_INDEX = 'index_import_source_users_on_namespace_id_and_status'
  SOURCE_NAME_INDEX = 'index_import_source_users_source_name_trgm'
  SOURCE_USERNAME_INDEX = 'index_import_source_users_source_username_trgm'

  def up
    add_concurrent_index :import_source_users, [:namespace_id, :status, :id], name: STATUS_INDEX
    add_concurrent_index :import_source_users, :source_name, name: SOURCE_NAME_INDEX, using: :gin,
      opclass: { path: :gin_trgm_ops }
    add_concurrent_index :import_source_users, :source_username, name: SOURCE_USERNAME_INDEX, using: :gin,
      opclass: { path: :gin_trgm_ops }
  end

  def down
    remove_concurrent_index_by_name :import_source_users, name: STATUS_INDEX
    remove_concurrent_index_by_name :import_source_users, name: SOURCE_NAME_INDEX
    remove_concurrent_index_by_name :import_source_users, name: SOURCE_USERNAME_INDEX
  end
end
