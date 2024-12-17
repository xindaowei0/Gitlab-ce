# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateMergeRequestApprovalMetrics < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    create_table :merge_request_approval_metrics, id: false do |t|
      t.references :merge_request, primary_key: true, default: nil, index: false, foreign_key: { on_delete: :cascade }
      t.datetime_with_timezone :last_approved_at
    end
  end
end
