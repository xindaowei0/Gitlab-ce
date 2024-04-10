# frozen_string_literal: true

class CreateImportSourceUsers < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  def up
    create_table :import_source_users do |t|
      t.bigint :placeholder_user_id
      t.bigint :reassign_to_user_id
      t.bigint :namespace_id, null: false
      t.timestamps_with_timezone null: false
      t.integer :status, null: false, limit: 2, default: 0
      t.text :source_username, limit: 255
      t.text :source_name, limit: 255
      t.text :source_user_identifier, null: false, limit: 255
      t.text :source_hostname, null: false, limit: 255
      t.text :import_type, null: false, limit: 255
    end
  end

  def down
    drop_table :import_source_users
  end
end
