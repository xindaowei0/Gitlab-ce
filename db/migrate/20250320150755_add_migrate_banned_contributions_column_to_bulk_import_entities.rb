# frozen_string_literal: true

class AddMigrateBannedContributionsColumnToBulkImportEntities < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :bulk_import_entities, :migrate_banned_contributions, :boolean, default: false, null: false
  end
end
