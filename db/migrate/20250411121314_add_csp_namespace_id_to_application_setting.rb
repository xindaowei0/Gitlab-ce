# frozen_string_literal: true

class AddCSPNamespaceIdToApplicationSetting < Gitlab::Database::Migration[2.2]
  milestone '18.0'
  enable_lock_retries!

  def change
    add_column :application_settings, :csp_namespace_id, :bigint, null: true
  end
end
