# frozen_string_literal: true

class FinalizeHkBackfillApprovalProjectRulesProtectedBranchesProjectId < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  def up
    ensure_batched_background_migration_is_finished(
      job_class_name: 'BackfillApprovalProjectRulesProtectedBranchesProjectId',
      table_name: TABLE_NAME,
      column_name: BATCH_COLUMN,
      job_arguments: [*JOB_ARGS],
      finalize: true
    )
  end

  def down; end
end
