# frozen_string_literal: true

class RemoveActionsAndApprovalSettingsFromSecurityPolicies < Gitlab::Database::Migration[2.2]
  milestone '17.3'
  enable_lock_retries!

  def change
    remove_column :security_policies, :actions, :jsonb
    remove_column :security_policies, :approval_settings, :jsonb
  end
end
