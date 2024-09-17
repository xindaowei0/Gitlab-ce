# frozen_string_literal: true

class AddStoragePercentUsedToZoektIndices < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def up
    add_column :zoekt_indices, :storage_percent_used, :float, default: 0, null: false
  end

  def down
    remove_column :zoekt_indices, :storage_percent_used
  end
end
