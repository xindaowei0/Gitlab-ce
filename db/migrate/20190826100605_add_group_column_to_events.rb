# frozen_string_literal: true

class AddGroupColumnToEvents < ActiveRecord::Migration[5.2]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  disable_ddl_transaction!

  def up
    add_column(:events, :group_id, :bigint)
    add_concurrent_foreign_key(:events, :namespaces, column: :group_id, on_delete: :cascade)
    add_concurrent_index(:events, :group_id)
  end

  def down
    remove_foreign_key_without_error(:events, column: :group_id)
    remove_concurrent_index(:events, :group_id) if index_exists?(:events, :group_id)
    remove_column(:events, :group_id)
  end
end
