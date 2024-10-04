# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillDeploymentMergeRequestsProjectId < BackfillDesiredShardingKeyJob
      operation_name :backfill_deployment_merge_requests_project_id
      feature_category :continuous_delivery
    end
  end
end
