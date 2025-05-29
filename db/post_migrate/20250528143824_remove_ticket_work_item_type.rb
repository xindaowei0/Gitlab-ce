# frozen_string_literal: true

class RemoveTicketWorkItemType < Gitlab::Database::Migration[2.3]
  TICKET_BASE_TYPE = 7
  TICKED_ID = 8

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '18.1'

  class MigrationWorkItemType < MigrationRecord
    self.table_name = 'work_item_types'
  end

  def up
    MigrationWorkItemType.where(base_type: TICKET_BASE_TYPE).delete_all
  end

  def down
    # no-op as rebuilding the type and associated records is a lot of information to put on a migration file.
    # If anyone needs to rollback this change in dev environments, they can use an importer to upsert type information
    # using the following commands in a Rails console:
    #
    # Gitlab::DatabaseImporters::WorkItems::BaseTypeImporter.upsert_types
    # Gitlab::DatabaseImporters::WorkItems::HierarchyRestrictionsImporter.upsert_restrictions
    # Gitlab::DatabaseImporters::WorkItems::RelatedLinksRestrictionsImporter.upsert_restrictions
  end
end
