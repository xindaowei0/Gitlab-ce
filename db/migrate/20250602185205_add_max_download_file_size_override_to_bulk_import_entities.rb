# frozen_string_literal: true

class AddMaxDownloadFileSizeOverrideToBulkImportEntities < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    add_column :bulk_import_entities, :max_download_file_size_override, :integer
  end
end
