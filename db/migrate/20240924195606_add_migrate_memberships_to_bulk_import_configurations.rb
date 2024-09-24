# frozen_string_literal: true

class AddMigrateMembershipsToBulkImportConfigurations < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  TABLE_NAME = :bulk_import_configurations
  COLUMN_NAME = :migrate_memberships

  def up
    add_column TABLE_NAME, COLUMN_NAME, :boolean, default: true, null: false
  end

  def down
    remove_column TABLE_NAME, COLUMN_NAME
  end
end
