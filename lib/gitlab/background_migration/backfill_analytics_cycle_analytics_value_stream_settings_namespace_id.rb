# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillAnalyticsCycleAnalyticsValueStreamSettingsNamespaceId < BackfillDesiredShardingKeyJob
      operation_name :backfill_analytics_cycle_analytics_value_stream_settings_namespace_id
      feature_category :value_stream_management
    end
  end
end
