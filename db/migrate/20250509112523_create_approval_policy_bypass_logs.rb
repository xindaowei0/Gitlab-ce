# frozen_string_literal: true

class CreateApprovalPolicyBypassLogs < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.0'

  def change
    create_table :approval_policy_bypass_logs do |t|
      t.references :project, null: false
      t.references :merge_request, null: true
      t.references :user, null: true
      t.bigint :security_policy_id
      t.text :source_branch, null: true, limit: 255
      t.text :reason, null: true, limit: 1024

      t.timestamps_with_timezone null: false
    end
  end
end
