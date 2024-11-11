# frozen_string_literal: true

# TODO: Convert to a post migration after another post migration to deal with any existing existing records.
class AddMultiNotNullConstraintToBulkImportEntities < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  disable_ddl_transaction!

  def up
    add_multi_column_not_null_constraint(:bulk_import_entities, :namespace_id, :project_id, :organization_id)
  end

  def down
    remove_multi_column_not_null_constraint(:bulk_import_entities, :namespace_id, :project_id, :organization_id)
  end
end
