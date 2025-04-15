# frozen_string_literal: true

class RemoveOrganizationIdFromMergeRequestDiffCommitUsers < Gitlab::Database::Migration[2.2]
  milestone '18.0'
  disable_ddl_transaction!

  TABLE_NAME = :merge_request_diff_commit_users
  INDEX_NAME = 'index_merge_request_diff_commit_users_on_org_id_name_email'

  def up
    # Note: This column is not used at all yet and can be dropped easily. It's null for all rows.
    # It was added in https://gitlab.com/gitlab-org/gitlab/-/merge_requests/185110

    # Remove foreign key first
    with_lock_retries do
      remove_foreign_key TABLE_NAME, column: :organization_id
    end

    # Remove unique index
    remove_concurrent_index_by_name TABLE_NAME, INDEX_NAME

    # Remove the column
    remove_column TABLE_NAME, :organization_id
  end

  def down
    add_column(TABLE_NAME, :organization_id, :bigint, if_not_exists: true)

    # Add back the index and foreign key that were dropped in up
    add_concurrent_index TABLE_NAME, %w[organization_id name email], unique: true, name: INDEX_NAME
    add_concurrent_foreign_key TABLE_NAME, :organizations, column: :organization_id,
      on_delete: :cascade
  end
end
