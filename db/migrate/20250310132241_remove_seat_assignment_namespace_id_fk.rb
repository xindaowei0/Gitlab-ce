# frozen_string_literal: true

class RemoveSeatAssignmentNamespaceIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  FROM_TABLE = :subscription_seat_assignments
  TO_TABLE = :namespaces

  def up
    return if Gitlab.com?

    with_lock_retries do
      remove_foreign_key FROM_TABLE, TO_TABLE, column: :namespace_id, if_exists: true
    end
  end

  def down
    return if Gitlab.com?

    add_concurrent_foreign_key FROM_TABLE, TO_TABLE, column: :namespace_id, name: :fk_0b6bc63773, on_delete: :cascade
  end
end
