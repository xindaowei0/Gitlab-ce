# frozen_string_literal: true

class IndexMemberRolesOnNamespaceIdOccupiesSeat < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.6'

  INDEX_NAME = 'index_member_roles_on_namespace_id_occupies_seat'

  def up
    add_concurrent_index :member_roles, [:namespace_id, :occupies_seat], name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :member_roles, INDEX_NAME
  end
end
