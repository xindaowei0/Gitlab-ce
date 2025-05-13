# frozen_string_literal: true

class UpdateOrganizationIdColumnInMergeRequestDiffCommitUsers < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  TABLE_NAME = :merge_request_diff_commit_users
  INDEX_NAME = 'index_merge_request_diff_commit_users_on_org_id_name_email'

  def up
    with_lock_retries do
      remove_foreign_key TABLE_NAME, column: :organization_id
    end

    remove_concurrent_index_by_name TABLE_NAME, INDEX_NAME

    # This column is not used at all yet and can be dropped easily. It's null for all rows.
    transaction do
      # rubocop:disable Migration/SchemaAdditionMethodsNoPost -- This column is being replaced in the same transaction with a column that has a default value
      add_column TABLE_NAME, :organization_id_tmp, :bigint, default: 1, null: false
      # rubocop:enable Migration/SchemaAdditionMethodsNoPost

      remove_column TABLE_NAME, :organization_id
      rename_column TABLE_NAME, :organization_id_tmp, :organization_id
    end
  end

  def down
    # Remove the newly set default and not null constraint
    transaction do
      add_column TABLE_NAME, :organization_id_tmp, :bigint
      remove_column TABLE_NAME, :organization_id
      rename_column TABLE_NAME, :organization_id_tmp, :organization_id
    end
  end
end
