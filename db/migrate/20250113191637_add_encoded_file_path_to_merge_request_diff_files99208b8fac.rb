# frozen_string_literal: true

class AddEncodedFilePathToMergeRequestDiffFiles99208b8fac < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    # rubocop:disable Migration/PreventAddingColumns -- Legacy migration
    add_column :merge_request_diff_files_99208b8fac, :encoded_file_path, :boolean, default: false, null: false
    # rubocop:enable Migration/PreventAddingColumns
  end
end
