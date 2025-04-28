# frozen_string_literal: true

class AddArchivedColumnToAnalyzerProjectStatuses < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  def up
    add_column :analyzer_project_statuses, :archived, :boolean, null: false, default: false
  end

  def down
    remove_column :analyzer_project_statuses, :archived
  end
end
