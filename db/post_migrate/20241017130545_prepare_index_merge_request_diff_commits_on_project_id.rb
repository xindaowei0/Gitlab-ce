# frozen_string_literal: true

class PrepareIndexMergeRequestDiffCommitsOnProjectId < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  disable_ddl_transaction!

  INDEX_NAME = 'index_merge_request_diff_commits_on_project_id'

  def up
    prepare_async_index :merge_request_diff_commits, :project_id, name: INDEX_NAME
  end

  def down
    unprepare_async_index :merge_request_diff_commits, INDEX_NAME
  end
end
