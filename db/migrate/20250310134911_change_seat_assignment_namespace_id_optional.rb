# frozen_string_literal: true

class ChangeSeatAssignmentNamespaceIdOptional < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    change_column_null :subscription_seat_assignments, :namespace_id, true
  end

  def down
    change_column_null :subscription_seat_assignments, :namespace_id, false
  end
end
