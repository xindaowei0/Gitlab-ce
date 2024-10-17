# frozen_string_literal: true

class AddNamespaceIdToAnalyticsCycleAnalyticsValueStreamSettings < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    add_column :analytics_cycle_analytics_value_stream_settings, :namespace_id, :bigint
  end
end
