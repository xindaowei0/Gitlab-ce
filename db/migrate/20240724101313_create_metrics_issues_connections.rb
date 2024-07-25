# frozen_string_literal: true

class CreateMetricsIssuesConnections < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.3'

  def up
    create_table :observability_metrics_issues_connections do |t|
      t.references :issue, null: false, foreign_key: { to_table: :issues, on_delete: :cascade }, index: true
      t.integer :metric_type, null: false
      t.text :metric_name, null: false, limit: 500

      t.timestamps_with_timezone null: false
    end
  end

  def down
    drop_table :observability_metrics_issues_connections
  end
end
