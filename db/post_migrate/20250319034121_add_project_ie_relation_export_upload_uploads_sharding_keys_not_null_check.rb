# frozen_string_literal: true

class AddProjectIeRelationExportUploadUploadsShardingKeysNotNullCheck < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_not_null_constraint :project_import_export_relation_export_upload_uploads, :project_id
  end

  def down
    remove_not_null_constraint :project_import_export_relation_export_upload_uploads, :project_id
  end
end
