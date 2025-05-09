# frozen_string_literal: true

class AddPipelineRoleSettingToApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def change
    add_column :application_settings, :pipeline_variables_disabled, :boolean, default: false, null: false
  end
end
