# frozen_string_literal: true

class ReplaceSubscriptionSeatAssignmentsNamespaceIdIdx < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  OLD_IDX_NAME = 'uniq_idx_subscription_seat_assignments_on_namespace_and_user'
  NEW_GLCOM_IDX_NAME = 'uniq_idx_subscription_seat_assignments_on_namespace_id_and_user'
  NEW_SM_IDX_NAME = 'uniq_idx_subscription_seat_assignments_on_user'

  def up
    # remove old unique index
    remove_concurrent_index :subscription_seat_assignments, [:namespace_id, :user_id], name: OLD_IDX_NAME

    # add partial unique index for .com
    add_concurrent_index :subscription_seat_assignments, [:namespace_id, :user_id],
      name: NEW_GLCOM_IDX_NAME, unique: true, where: "namespace_id IS NOT NULL"

    # add partial unique index for SM
    add_concurrent_index :subscription_seat_assignments, :user_id, name: NEW_SM_IDX_NAME, unique: true,
      where: "namespace_id IS NULL"
  end

  def down
    remove_concurrent_index :subscription_seat_assignments, [:namespace_id, :user_id], name: NEW_GLCOM_IDX_NAME
    remove_concurrent_index :subscription_seat_assignments, :user_id, name: NEW_SM_IDX_NAME
    add_concurrent_index :subscription_seat_assignments, [:namespace_id, :user_id], name: OLD_IDX_NAME, unique: true
  end
end
