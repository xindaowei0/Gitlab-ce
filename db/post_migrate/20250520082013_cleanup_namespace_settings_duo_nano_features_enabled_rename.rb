# frozen_string_literal: true

class CleanupNamespaceSettingsDuoNanoFeaturesEnabledRename < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  def up
    cleanup_concurrent_column_rename :namespace_settings, :duo_nano_features_enabled,
      :duo_core_features_enabled
  end

  def down
    undo_cleanup_concurrent_column_rename :namespace_settings, :duo_nano_features_enabled,
      :duo_core_features_enabled, batch_column_name: :namespace_id
  end
end
