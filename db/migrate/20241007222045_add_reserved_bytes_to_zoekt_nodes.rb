# frozen_string_literal: true

class AddReservedBytesToZoektNodes < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    add_column :zoekt_nodes, :reserved_bytes, :bigint, default: 0, null: false
  end
end
