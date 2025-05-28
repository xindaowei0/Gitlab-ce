# frozen_string_literal: true

class QueueSyncPolicyApprovalProjectRulesWithMissingProtectedBranches < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "SynchronizePolicyApprovalProjectRulesWithMissingProtectedBranches"

  def up
    queue_batched_background_migration(
      MIGRATION,
      :approval_project_rules,
      :id,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :approval_project_rules, :id, [])
  end
end
