# frozen_string_literal: true

class QueueUpdateRequireDpopForManageApiEndpointsNamespaceSettings < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "UpdateRequireDpopForManageApiEndpointsNamespaceSettings"
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100
  DELAY_INTERVAL = 2.minutes

  def up
    queue_batched_background_migration(
      MIGRATION,
      :namespace_settings,
      :require_dpop_for_manage_api_endpoints,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :namespace_settings, :require_dpop_for_manage_api_endpoints, [])
  end
end
