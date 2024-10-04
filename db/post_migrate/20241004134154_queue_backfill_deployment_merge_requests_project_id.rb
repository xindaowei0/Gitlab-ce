# frozen_string_literal: true

class QueueBackfillDeploymentMergeRequestsProjectId < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  MIGRATION = "BackfillDeploymentMergeRequestsProjectId"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    queue_batched_background_migration(
      MIGRATION,
      :deployment_merge_requests,
      :deployment_id,
      :project_id,
      :deployments,
      :project_id,
      :deployment_id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      batch_class_name: 'LooseIndexScanBatchingStrategy',
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(
      MIGRATION,
      :deployment_merge_requests,
      :deployment_id,
      [
        :project_id,
        :deployments,
        :project_id,
        :deployment_id
      ]
    )
  end
end
