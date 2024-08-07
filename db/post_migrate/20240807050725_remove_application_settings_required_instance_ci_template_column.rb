# frozen_string_literal: true

class RemoveApplicationSettingsRequiredInstanceCiTemplateColumn < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.3'

  def up
    remove_column :application_settings, :required_instance_ci_template, if_exists: true
  end

  def down
    add_column :application_settings, :required_instance_ci_template, :text, limit: 255, if_not_exists: true
  end
end
