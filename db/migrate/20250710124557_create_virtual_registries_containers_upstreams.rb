# frozen_string_literal: true

class CreateVirtualRegistriesContainersUpstreams < Gitlab::Database::Migration[2.3]
  milestone '18.2'
  disable_ddl_transaction!

  TABLE_NAME = :virtual_registries_containers_upstreams
  INDEX_NAME = 'virtual_registries_containers_upstreams_on_group_id'

  def up
    with_lock_retries do
      create_table TABLE_NAME, if_not_exists: true do |t|
        t.references :group,
          null: false,
          index: { name: INDEX_NAME },
          foreign_key: { to_table: :namespaces, on_delete: :cascade }
        t.timestamps_with_timezone null: false
        t.integer :cache_validity_hours, limit: 2, null: false, default: 24
        t.jsonb :credentials
        t.text :url, null: false
        t.text :name, null: false, default: ''
        t.text :description
      end
    end

    add_text_limit TABLE_NAME, :url, 255
    add_text_limit TABLE_NAME, :name, 255
    add_text_limit TABLE_NAME, :description, 1024

    constraint = check_constraint_name(TABLE_NAME.to_s, 'cache_validity_hours', 'zero_or_positive')
    add_check_constraint(TABLE_NAME, 'cache_validity_hours >= 0', constraint)
  end

  def down
    drop_table TABLE_NAME, if_exists: true
  end
end
