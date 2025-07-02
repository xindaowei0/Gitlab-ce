# frozen_string_literal: true

class RemoveSingletonColumnFromSecurityPolicySettings < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.4'

  INDEX_NAME = 'index_security_policy_settings_on_singleton'
  CHECK_CONSTRAINT_NAME = 'check_singleton'

  def up
    remove_check_constraint :security_policy_settings, CHECK_CONSTRAINT_NAME
    remove_concurrent_index_by_name :security_policy_settings, INDEX_NAME

    with_lock_retries do
      remove_column :security_policy_settings, :singleton
    end
  end

  def down
    with_lock_retries do
      add_column :security_policy_settings, :singleton, :boolean, null: false, default: true,
        comment: 'Always true, used for singleton enforcement'
    end

    add_check_constraint :security_policy_settings, "(singleton IS TRUE)", CHECK_CONSTRAINT_NAME
    add_concurrent_index :security_policy_settings, :singleton, name: INDEX_NAME
  end
end
