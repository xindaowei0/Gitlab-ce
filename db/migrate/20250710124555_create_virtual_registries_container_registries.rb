# frozen_string_literal: true

class CreateVirtualRegistriesContainerRegistries < Gitlab::Database::Migration[2.3]
  milestone '18.3'
  disable_ddl_transaction!

  TABLE_NAME = :virtual_registries_container_registries
  INDEX_NAME = 'virtual_registries_container_registries_on_unique_group_ids'

  def up
    with_lock_retries do
      create_table TABLE_NAME, if_not_exists: true do |t|
        t.references :group,
          null: false,
          index: false,
          foreign_key: { to_table: :namespaces, on_delete: :cascade }

        t.timestamps_with_timezone null: false
        t.text :name, null: false, default: ''
        t.text :description

        t.index [:group_id, :name], unique: true, name: INDEX_NAME
      end
    end

    add_text_limit TABLE_NAME, :name, 255
    add_text_limit TABLE_NAME, :description, 1024
  end

  def down
    drop_table TABLE_NAME, if_exists: true
  end
end
