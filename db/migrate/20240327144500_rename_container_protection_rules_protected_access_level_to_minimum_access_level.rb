# frozen_string_literal: true

class RenameContainerProtectionRulesProtectedAccessLevelToMinimumAccessLevel < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  disable_ddl_transaction!

  def up
    if column_exists?(:container_registry_protection_rules, :push_protected_up_to_access_level)
      rename_column_concurrently :container_registry_protection_rules, :push_protected_up_to_access_level,
        :minimum_access_level_for_push
    end

    return unless column_exists?(:container_registry_protection_rules, :delete_protected_up_to_access_level)

    rename_column_concurrently :container_registry_protection_rules, :delete_protected_up_to_access_level,
      :minimum_access_level_for_delete
  end

  def down
    if column_exists?(:container_registry_protection_rules, :minimum_access_level_for_push)
      undo_rename_column_concurrently :container_registry_protection_rules, :push_protected_up_to_access_level,
        :minimum_access_level_for_push
    end

    return unless column_exists?(:container_registry_protection_rules, :minimum_access_level_for_delete)

    undo_rename_column_concurrently :container_registry_protection_rules, :delete_protected_up_to_access_level,
      :minimum_access_level_for_delete
  end
end
