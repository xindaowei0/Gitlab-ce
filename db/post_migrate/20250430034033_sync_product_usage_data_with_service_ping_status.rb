# frozen_string_literal: true

# This migration sets gitlab_product_usage_data_enabled to false in service_ping_settings
# when usage_ping_enabled is false in application settings.
class SyncProductUsageDataWithServicePingStatus < Gitlab::Database::Migration[2.3]
  milestone '17.11'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    # Update service_ping_settings to set gitlab_product_usage_data_enabled to false
    # if usage_ping_enabled is false
    execute <<~SQL
      UPDATE application_settings
      SET service_ping_settings =#{' '}
        COALESCE(service_ping_settings, '{}'::jsonb) ||#{' '}
        jsonb_build_object('gitlab_product_usage_data_enabled', false)
      WHERE usage_ping_enabled = false
    SQL
  end

  def down
    # no-op
  end
end
