# frozen_string_literal: true

class AddDuoNanoFeaturesEnabledToNamespaceSettings < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  disable_ddl_transaction!

  INDEX_NAME = 'idx_ns_settings_on_ns_id_with_duo_nano_enabled'

  def up
    with_lock_retries do
      add_column :namespace_settings, :duo_nano_features_enabled, :boolean, default: false, null: false
    end

    add_concurrent_index :namespace_settings, :namespace_id,
      name: INDEX_NAME,
      where: 'duo_nano_features_enabled = true'
  end

  def down
    remove_concurrent_index_by_name :namespace_settings, INDEX_NAME

    with_lock_retries do
      remove_column :namespace_settings, :duo_nano_features_enabled
    end
  end
end
