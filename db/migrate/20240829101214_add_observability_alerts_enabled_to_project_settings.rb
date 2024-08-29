# frozen_string_literal: true

class AddObservabilityAlertsEnabledToProjectSettings < Gitlab::Database::Migration[2.2]
  enable_lock_retries!

  milestone '17.4'

  def change
    add_column :project_settings, :observability_alerts_enabled, :boolean, default: true, null: false
  end

  def down
    remove_column :project_settings, :observability_alerts_enabled, if_exists: true
  end
end
