# frozen_string_literal: true

class DisableProductUsageDataCollectionForOfflineLicenses < Gitlab::Database::Migration[2.3]
  milestone '18.0'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    return unless License.current&.offline_cloud_license?

    execute <<~SQL
        UPDATE application_settings
        SET service_ping_settings =#{' '}
          COALESCE(service_ping_settings, '{}'::jsonb) ||#{' '}
          jsonb_build_object('gitlab_product_usage_data_enabled', false)
    SQL
  end
end
