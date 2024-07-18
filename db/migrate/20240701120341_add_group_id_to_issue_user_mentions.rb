# frozen_string_literal: true

class AddGroupIdToIssueUserMentions < Gitlab::Database::Migration[2.2]
  milestone '17.2'
  disable_ddl_transaction!

  def change
    add_column :issue_user_mentions, :group_id, :bigint

    add_concurrent_foreign_key :issue_user_mentions, :namespaces, column: :group_id, primary_key: :id
  end
end
