# frozen_string_literal: true

class DropZoektShards < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    drop_table :zoekt_shards
  end
end
