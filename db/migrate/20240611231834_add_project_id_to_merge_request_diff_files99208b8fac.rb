# frozen_string_literal: true

class AddProjectIdToMergeRequestDiffFiles99208b8fac < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def change
    add_column :merge_request_diff_files_99208b8fac, :project_id, :bigint
  end
end
