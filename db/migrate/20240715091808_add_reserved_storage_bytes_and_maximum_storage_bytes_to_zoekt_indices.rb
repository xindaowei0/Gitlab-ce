# frozen_string_literal: true

class AddReservedStorageBytesAndMaximumStorageBytesToZoektIndices < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def change
    add_column :zoekt_indices, :add_reserved_storage_bytes, :bigint
    add_column :zoekt_indices, :maximum_storage_bytes, :bigint
  end
end
