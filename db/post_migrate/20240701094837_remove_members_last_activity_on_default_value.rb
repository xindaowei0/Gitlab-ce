# frozen_string_literal: true

class RemoveMembersLastActivityOnDefaultValue < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  TABLE_NAME = :members
  COLUMN_NAME = :last_activity_on

  def up
    change_column_default TABLE_NAME, COLUMN_NAME, to: nil
  end

  def down
    change_column_default TABLE_NAME, COLUMN_NAME, -> { 'NOW()' }
  end
end
