# frozen_string_literal: true

class AddDuoRemoteFlowsEnabledToProjectSettings < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def up
    add_column :project_settings, :duo_remote_flows_enabled, :boolean, default: false, null: false
  end

  def down
    remove_column :project_settings, :duo_remote_flows_enabled, if_exists: true
  end
end
