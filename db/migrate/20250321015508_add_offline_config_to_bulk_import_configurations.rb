# frozen_string_literal: true

class AddOfflineConfigToBulkImportConfigurations < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    add_column :bulk_import_configurations, :offline, :boolean, default: false, null: false
    add_column :bulk_import_configurations, :export_prefix, :text
    add_column :bulk_import_configurations, :bucket, :text
    add_column :bulk_import_configurations, :offline_entities_mapping, :jsonb
    add_column :bulk_import_configurations, :encrypted_object_storage_credentials, :jsonb
    add_column :bulk_import_configurations, :encrypted_object_storage_credentials_iv, :jsonb

    add_text_limit :bulk_import_configurations, :export_prefix, 255
    add_text_limit :bulk_import_configurations, :bucket, 255
  end

  def down
    remove_column :bulk_import_configurations, :offline
    remove_column :bulk_import_configurations, :export_prefix
    remove_column :bulk_import_configurations, :bucket
    remove_column :bulk_import_configurations, :offline_entities_mapping
    remove_column :bulk_import_configurations, :encrypted_object_storage_credentials
    remove_column :bulk_import_configurations, :encrypted_object_storage_credentials_iv
  end
end
