# frozen_string_literal: true

class AddCustomRoleApproversToScanResultPolicies < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '17.7'

  def change
    add_column :scan_result_policies, :custom_role_approvers, :integer, array: true, default: [], null: false
  end
end
