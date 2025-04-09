# frozen_string_literal: true

class ScheduleDropIndexMrDiffCommitUsersNameEmail < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  INDEX_NAME = 'index_merge_request_diff_commit_users_on_name_and_email'
  COLUMNS = [:name, :email]

  # This index was made redundant by adding a new unique index on (organization_id, name, email)
  # References: https://gitlab.com/gitlab-org/gitlab/-/issues/517131
  # TODO: Index to be destroyed synchronously in https://gitlab.com/gitlab-org/gitlab/-/issues/526298

  def up
    prepare_async_index_removal :merge_request_diff_commit_users, COLUMNS, name: INDEX_NAME
  end

  def down
    unprepare_async_index :merge_request_diff_commit_users, COLUMNS, name: INDEX_NAME
  end
end
