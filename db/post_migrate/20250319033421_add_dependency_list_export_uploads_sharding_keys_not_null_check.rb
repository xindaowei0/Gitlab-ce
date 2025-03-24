# frozen_string_literal: true

class AddDependencyListExportUploadsShardingKeysNotNullCheck < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_multi_column_not_null_constraint(:dependency_list_export_uploads, :organization_id, :namespace_id, :project_id)
  end

  def down
    remove_multi_column_not_null_constraint(:dependency_list_export_uploads, :organization_id, :namespace_id,
      :project_id)
  end
end
