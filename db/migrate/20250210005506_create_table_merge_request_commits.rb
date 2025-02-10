# frozen_string_literal: true

class CreateTableMergeRequestCommits < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    create_table :merge_request_commits, if_not_exists: true do |t|
      t.bigint :merge_request_id, null: false, index: true
      t.bigint :project_id, null: false, index: true
      t.bigint :parent_ids, array: true, default: [], null: false
      t.bigint :commit_author_id
      t.bigint :committer_id
      t.binary :sha, null: false, index: true, unique: true
      t.timestamp :authored_date, null: false
      t.timestamp :committed_date, null: false
      t.timestamps null: false
    end

    add_concurrent_foreign_key :merge_request_commits, :merge_requests, column: :merge_request_id, on_delete: :cascade
    add_concurrent_foreign_key :merge_request_commits, :projects, column: :project_id, on_delete: :cascade

    add_column :merge_request_diffs, :merge_request_commit_root_id, :bigint, if_not_exists: true

    add_column :merge_request_diffs, :merge_request_commit_head_id, :bigint, if_not_exists: true

    add_concurrent_index :merge_request_diffs, :merge_request_commit_root_id
    add_concurrent_index :merge_request_diffs, :merge_request_commit_head_id

    add_concurrent_foreign_key :merge_request_diffs, :merge_request_commits, column: :merge_request_commit_root_id, on_delete: :cascade
    add_concurrent_foreign_key :merge_request_diffs, :merge_request_commits, column: :merge_request_commit_head_id, on_delete: :cascade
  end

  # alter table merge_request_diffs drop column merge_request_commit_root_id; alter table merge_request_diffs drop column merge_request_commit_head_id; drop table merge_request_commits;
  def down
    drop_table :merge_request_commits, if_exists: true
    remove_column :merge_request_diffs, :merge_request_commit_root_id, if_exists: true
    remove_column :merge_request_diffs, :merge_request_commit_head_id, if_exists: true
  end
end
