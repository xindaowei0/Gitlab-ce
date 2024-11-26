# frozen_string_literal: true

class AddIndexOnMergeRequestDiffsIdAndProjectId < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  INDEX_NAME = 'index_merge_request_diffs_on_project_id_and_id'

  def up
    # rubocop:disable Migration/PreventIndexCreation -- This index will replace index_merge_request_diffs_on_project_id
    prepare_async_index :merge_request_diffs, [:id, :project_id], name: INDEX_NAME
    # rubocop:enable Migration/PreventIndexCreation
  end

  def down
    unprepare_async_index :merge_request_diffs, [:id, :project_id], name: INDEX_NAME
  end
end
