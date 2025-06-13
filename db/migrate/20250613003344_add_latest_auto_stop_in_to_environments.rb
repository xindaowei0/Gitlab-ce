# frozen_string_literal: true

class AddLatestAutoStopInToEnvironments < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    with_lock_retries do
      add_column :environments, :latest_configured_auto_stop_in, :text, if_not_exists: true
    end

    add_text_limit :environments, :latest_configured_auto_stop_in, 255
  end

  def down
    with_lock_retries do
      remove_column :environments, :latest_configured_auto_stop_in
    end
  end
end
