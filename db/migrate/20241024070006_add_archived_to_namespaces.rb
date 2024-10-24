# frozen_string_literal: true

class AddArchivedToNamespaces < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  # rubocop:disable Migration/AddColumnsToWideTables -- use for groups settings
  def change
    add_column :namespaces, :archived, :boolean, default: false, null: false
  end
  # rubocop:enable Migration/AddColumnsToWideTables
end
