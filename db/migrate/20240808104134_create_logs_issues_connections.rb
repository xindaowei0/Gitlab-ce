# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateLogsIssuesConnections < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.4'

  def up
    create_table :observability_logs_issues_connections do |t|
      t.references :issue, null: false, foreign_key: { to_table: :issues, on_delete: :cascade }, index: false
      t.bigint :project_id, null: false, index: true
      t.text :service_name, null: false, limit: 500
      t.integer :severity_number, null: false, limit: 2
      t.datetime_with_timezone :log_timestamp, null: false
      t.text :trace_identifier, null: false, limit: 128
      t.text :log_fingerprint, null: false, limit: 128
      t.timestamps_with_timezone null: false

      t.index [:issue_id, :service_name, :severity_number, :log_timestamp, :log_fingerprint, :trace_identifier],
        unique: true,
        name: 'idx_o11y_log_issue_conn_on_issue_id_logs_search_metadata'
    end
  end

  def down
    drop_table :observability_logs_issues_connections
  end
end
