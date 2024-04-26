# frozen_string_literal: true

class AddCreatedByToGroups < Gitlab::Database::Migration[2.2]
  milestone '17.0'
  disable_ddl_transaction!

  def up
    add_column :namespace_details, :creator_id, :bigint
    add_concurrent_index :namespace_details, :creator_id
    add_concurrent_foreign_key(:namespace_details, :users, column: :creator_id, on_delete: :nullify)
  end

  def down
    remove_column :namespace_details, :creator_id, if_exists: true
  end
end
