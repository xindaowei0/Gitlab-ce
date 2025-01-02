# frozen_string_literal: true

class CreateMergeRequestApprovalMetrics < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    create_table :merge_request_approval_metrics, id: false do |t|
      t.references :merge_request, primary_key: true, index: false, foreign_key: { on_delete: :cascade }
      t.datetime_with_timezone :last_approved_at, null: false
      t.references :target_project, null: false, foreign_key: { to_table: :projects, on_delete: :cascade }
    end
  end
end
