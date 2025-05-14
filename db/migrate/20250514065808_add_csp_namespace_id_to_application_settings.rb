# frozen_string_literal: true

class AddCSPNamespaceIdToApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  INDEX_NAME = 'index_application_settings_on_csp_namespace_id'

  def up
    add_column :application_settings, :csp_namespace_id, :bigint, null: true
    add_concurrent_index :application_settings, :csp_namespace_id, name: INDEX_NAME
    add_concurrent_foreign_key :application_settings, :namespaces, column: :csp_namespace_id, on_delete: :nullify
  end

  def down
    remove_foreign_key_if_exists :application_settings, column: :csp_namespace_id
    remove_concurrent_index_by_name :application_settings, INDEX_NAME
    remove_column :application_settings, :csp_namespace_id
  end
end
