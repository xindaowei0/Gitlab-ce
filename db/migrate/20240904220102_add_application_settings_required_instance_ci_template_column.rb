# frozen_string_literal: true

class AddApplicationSettingsRequiredInstanceCiTemplateColumn < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  enable_lock_retries!

  def up
    add_column :application_settings, :required_instance_ci_template, :text
    add_text_limit :application_settings, :required_instance_ci_template, 1024
  end

  def down
    remove_column :application_settings, :required_instance_ci_template
  end
end
