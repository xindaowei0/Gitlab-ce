# frozen_string_literal: true

class AddImportExportUploadUploadsShardingKeysNotNullCheck < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_multi_column_not_null_constraint(:import_export_upload_uploads, :project_id, :namespace_id)
  end

  def down
    remove_multi_column_not_null_constraint(:import_export_upload_uploads, :project_id, :namespace_id)
  end
end
