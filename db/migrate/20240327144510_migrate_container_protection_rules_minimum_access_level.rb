# frozen_string_literal: true

class MigrateContainerProtectionRulesMinimumAccessLevel < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class ContainerProtectionRule < MigrationRecord
    self.table_name = 'container_registry_protection_rules'
  end

  def migrate_minimum_access_level_for_push(old_access_level, new_access_level)
    ContainerProtectionRule.where(push_protected_up_to_access_level: old_access_level)
                           .update_all(minimum_access_level_for_push: new_access_level)
  end

  def undo_migrate_minimum_access_level_for_push(old_access_level, new_access_level)
    ContainerProtectionRule.where(minimum_access_level_for_push: new_access_level)
                           .update_all(push_protected_up_to_access_level: old_access_level)
  end

  def migrate_minimum_access_level_for_delete(old_access_level, new_access_level)
    ContainerProtectionRule.where(delete_protected_up_to_access_level: old_access_level)
                           .update_all(minimum_access_level_for_delete: new_access_level)
  end

  def undo_migrate_minimum_access_level_for_delete(old_access_level, new_access_level)
    ContainerProtectionRule.where(minimum_access_level_for_delete: new_access_level)
                           .update_all(delete_protected_up_to_access_level: old_access_level)
  end

  def up
    migrate_minimum_access_level_for_push(Gitlab::Access::OWNER, Gitlab::Access::ADMIN)
    migrate_minimum_access_level_for_push(Gitlab::Access::MAINTAINER, Gitlab::Access::OWNER)
    migrate_minimum_access_level_for_push(Gitlab::Access::DEVELOPER, Gitlab::Access::MAINTAINER)

    migrate_minimum_access_level_for_delete(Gitlab::Access::OWNER, Gitlab::Access::ADMIN)
    migrate_minimum_access_level_for_delete(Gitlab::Access::MAINTAINER, Gitlab::Access::OWNER)
    migrate_minimum_access_level_for_delete(Gitlab::Access::DEVELOPER, Gitlab::Access::MAINTAINER)
  end

  def down
    undo_migrate_minimum_access_level_for_push(Gitlab::Access::DEVELOPER, Gitlab::Access::MAINTAINER)
    undo_migrate_minimum_access_level_for_push(Gitlab::Access::MAINTAINER, Gitlab::Access::OWNER)
    undo_migrate_minimum_access_level_for_push(Gitlab::Access::OWNER, Gitlab::Access::ADMIN)

    undo_migrate_minimum_access_level_for_delete(Gitlab::Access::DEVELOPER, Gitlab::Access::MAINTAINER)
    undo_migrate_minimum_access_level_for_delete(Gitlab::Access::MAINTAINER, Gitlab::Access::OWNER)
    undo_migrate_minimum_access_level_for_delete(Gitlab::Access::OWNER, Gitlab::Access::ADMIN)
  end
end
