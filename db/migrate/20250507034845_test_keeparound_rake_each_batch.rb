# frozen_string_literal: true

class TestKeeparoundRakeEachBatch < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '18.0'

  def up
    MergeRequestDiff.by_project_id(278964).each_batch(of: 100) do |batch|
      batch.select(:id, :start_commit_sha, :head_commit_sha, :diff_type).to_a
    end
  end
end
