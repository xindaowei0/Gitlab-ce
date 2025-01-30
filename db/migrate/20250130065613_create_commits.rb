# frozen_string_literal: true

class CreateCommits < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :merge_request_commits do |t|
      t.datetime :authored_date
      t.datetime :committed_date
      t.binary :sha, null: false
      t.text :message
      t.jsonb :trailers, null: false
      t.bigint :commit_author_id
      t.bigint :committer_id
      t.bigint :project_id
    end
  end
end
