# frozen_string_literal: true

class CreateMergeRequestCommitsMetadata < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  # rubocop:disable Migration/EnsureFactoryForTable, Lint/RedundantCopDisableDirective -- False positive
  def up
    create_table :merge_request_commits_metadata,
      options: 'PARTITION BY RANGE(project_id)',
      primary_key: [:id, :project_id] do |t|
      # rubocop:disable Migration/Datetime -- We are keeping it the same with
      # `merge_request_diff_commits` wherein they are timestamps without timezone
      t.datetime :authored_date
      t.datetime :committed_date
      # rubocop:enable Migration/Datetime

      t.bigserial :id, null: false
      t.bigserial :project_id, null: false
      t.bigserial :commit_author_id
      t.bigserial :committer_id

      t.binary :sha, null: false

      # rubocop:disable Migration/AddLimitToTextColumns -- We are keeping it the
      # same with `merge_request_diff_commits` wherein message has no limit
      t.text :message
      # rubocop:enable Migration/AddLimitToTextColumns

      t.jsonb :trailers, null: false, default: {}
      t.index [:project_id, :sha], unique: true
    end
  end
  # rubocop:enable Migration/EnsureFactoryForTable, Lint/RedundantCopDisableDirective

  def down
    drop_table :merge_request_commits_metadata
  end
end
