# frozen_string_literal: true

class AddCiPipelineSettingsToApplicationSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.11'

  def up
    with_lock_retries do
      add_column :application_settings, :ci_pipeline_settings, :jsonb, default: {}, null: false, if_not_exists: true
    end

    add_check_constraint(
      :application_settings,
      "(jsonb_typeof(ci_pipeline_settings) = 'object')",
      'check_application_settings_ci_pipeline_settings_is_hash'
    )
  end

  def down
    remove_check_constraint :application_settings, 'check_application_settings_ci_pipeline_settings_is_hash'
    with_lock_retries do
      remove_column :application_settings, :ci_pipeline_settings, if_exists: true
    end
  end
end
