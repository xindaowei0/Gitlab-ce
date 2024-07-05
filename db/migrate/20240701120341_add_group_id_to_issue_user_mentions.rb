# frozen_string_literal: true

class AddGroupIdToIssueUserMentions < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def change
    add_column :issue_user_mentions, :group_id, :bigint
  end
end
