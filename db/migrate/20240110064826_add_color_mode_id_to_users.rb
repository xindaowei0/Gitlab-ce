# frozen_string_literal: true

class AddColorModeIdToUsers < Gitlab::Database::Migration[2.2]
  milestone '16.9'
  disable_ddl_transaction!

  # rubocop:disable Migration/AddColumnsToWideTables -- consistent with theme_id
  def up
    with_lock_retries do
      add_column :users, :color_mode_id, :integer, if_not_exists: true
    end
  end
  # rubocop:enable Migration/AddColumnsToWideTables

  def down
    with_lock_retries do
      remove_column :users, :color_mode_id, if_exists: true
    end
  end
end
