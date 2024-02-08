# frozen_string_literal: true

class AddExitCodeToBuildsMetadata < Gitlab::Database::Migration[2.2]
  enable_lock_retries!

  milestone '16.9'

  def change
    add_column :p_ci_builds_metadata, :exit_code, :integer, null: true
  end
end
