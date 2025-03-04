# frozen_string_literal: true

class PrepareIndexApprovalMergeRequestRulesUsersOnProjectId < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  INDEX_NAME = 'index_approval_merge_request_rules_users_on_project_id'

  def up
    prepare_async_index :approval_merge_request_rules_users, :project_id, name: INDEX_NAME
  end

  def down
    unprepare_async_index :approval_merge_request_rules_users, INDEX_NAME
  end
end
