# frozen_string_literal: true

class AddOrganizationToBulkImportEntities < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  disable_ddl_transaction!

  # TODO: Break up into 2 migrations (or work out how I'm supposed to add a new foreign key in 1)
  def change
    add_column :bulk_import_entities, :organization_id, :bigint

    add_concurrent_foreign_key(
      :bulk_import_entities,
      :organizations,
      column: :organization_id,
      foreign_key: true,
      on_delete: :cascade
    )
  end
end
