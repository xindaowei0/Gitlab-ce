# frozen_string_literal: true

class RenameNamespaceSettingsDuoNanoFeaturesEnabledToDuoCoreFeatureEnabled < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    rename_column_concurrently :namespace_settings, :duo_nano_features_enabled,
      :duo_core_features_enabled, batch_column_name: :namespace_id
  end

  def down
    undo_rename_column_concurrently :namespace_settings, :duo_nano_features_enabled,
      :duo_core_features_enabled
  end
end
