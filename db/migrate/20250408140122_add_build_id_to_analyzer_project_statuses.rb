# frozen_string_literal: true

class AddBuildIdToAnalyzerProjectStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    add_column :analyzer_project_statuses, :build_id, :bigint, null: true
  end
end
