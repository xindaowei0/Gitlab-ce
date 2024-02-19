# frozen_string_literal: true

class AddUseClickHouseForAnalyticsToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '16.10'

  def change
    add_column :application_settings, :use_clickhouse_for_analytics, :boolean, default: false, null: false
  end
end
