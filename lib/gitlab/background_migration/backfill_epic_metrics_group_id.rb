# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillEpicMetricsGroupId < BackfillDesiredShardingKeyJob
      operation_name :backfill_epic_metrics_group_id
      feature_category :metrics
    end
  end
end
