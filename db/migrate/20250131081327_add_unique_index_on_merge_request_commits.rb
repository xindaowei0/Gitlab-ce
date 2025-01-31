# frozen_string_literal: true

class AddUniqueIndexOnMergeRequestCommits < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    add_index :merge_request_commits, [:project_id, :sha], unique: true
  end
end
