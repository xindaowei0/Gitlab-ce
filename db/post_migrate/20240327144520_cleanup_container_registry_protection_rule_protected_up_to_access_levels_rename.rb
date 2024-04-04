# frozen_string_literal: true

class CleanupContainerRegistryProtectionRuleProtectedUpToAccessLevelsRename < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  disable_ddl_transaction!

  def up
    unless column_exists?(:container_registry_protection_rules, :minimum_access_level_for_push) &&
        column_exists?(:container_registry_protection_rules, :push_protected_up_to_access_level)
      raise 'New column `minimum_access_level_for_push` needs to exist ' \
            'before old column `push_protected_up_to_access_level` can be removed. ' \
            'Please check the migration status.'
    end

    cleanup_concurrent_column_rename :container_registry_protection_rules, :push_protected_up_to_access_level,
      :minimum_access_level_for_push

    unless column_exists?(:container_registry_protection_rules, :minimum_access_level_for_delete) &&
        column_exists?(:container_registry_protection_rules, :delete_protected_up_to_access_level)
      raise 'New column `minimum_access_level_for_delete` needs to exist ' \
            'before old column `delete_protected_up_to_access_level` can be removed. ' \
            'Please check the migration status.'
    end

    cleanup_concurrent_column_rename :container_registry_protection_rules, :delete_protected_up_to_access_level,
      :minimum_access_level_for_delete
  end

  def down
    unless column_exists?(:container_registry_protection_rules,
      :minimum_access_level_for_push) && !column_exists?(:container_registry_protection_rules,
        :push_protected_up_to_access_level)
      raise 'New column `minimum_access_level_for_push` does not exist, but is expected. ' \
            'Or, old column `push_protected_up_to_access_level` exists, but is not expected to exist. ' \
            'Please check the migration status.'
    end

    undo_cleanup_concurrent_column_rename :container_registry_protection_rules, :push_protected_up_to_access_level,
      :minimum_access_level_for_push

    unless column_exists?(:container_registry_protection_rules,
      :minimum_access_level_for_delete) && !column_exists?(:container_registry_protection_rules,
        :delete_protected_up_to_access_level)
      raise 'New column `minimum_access_level_for_delete` does not exist, but is expected. ' \
            'Or, old column `delete_protected_up_to_access_level` exists, but is not expected to exist. ' \
            'Please check the migration status.'
    end

    undo_cleanup_concurrent_column_rename :container_registry_protection_rules, :delete_protected_up_to_access_level,
      :minimum_access_level_for_delete
  end
end
