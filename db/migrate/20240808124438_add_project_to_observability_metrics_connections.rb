# frozen_string_literal: true

class AddProjectToObservabilityMetricsConnections < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def change
    add_column :observability_metrics_issues_connections, :project_id, :bigint
  end
end
