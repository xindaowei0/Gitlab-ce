# frozen_string_literal: true

class AddSecurityPolicyIdToSecurityPipelineExecutionSchedules < Gitlab::Database::Migration[2.2]
  SECURITY_POLICIES_INDEX_NAME = 'idx_security_pipeline_execution_schedules_on_security_policies'

  milestone '17.7'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key(
      :security_pipeline_execution_schedules,
      :security_policies,
      column: :security_policy_id,
      on_delete: :cascade,
      null: false,
      index: { name: SECURITY_POLICIES_INDEX_NAME }
    )
  end

  def down
    with_lock_retries do
      remove_foreign_key :security_pipeline_execution_schedules, column: :security_policy_id
    end
  end
end
