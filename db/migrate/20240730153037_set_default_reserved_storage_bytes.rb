# frozen_string_literal: true

class SetDefaultReservedStorageBytes < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def up
    change_column_default :zoekt_indices, :reserved_storage_bytes, from: nil, to: 0
  end

  def down
    change_column_default :zoekt_indices, :reserved_storage_bytes, from: 0, to: nil
  end
end
