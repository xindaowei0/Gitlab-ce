# frozen_string_literal: true

class AddColumnsToPCiBuilds < Gitlab::Database::Migration[2.3]
  milestone '18.3'
  disable_ddl_transaction!

  # rubocop:disable Migration/PreventAddingColumns -- adding them to new table will add overhead
  def up
    with_lock_retries do
      add_column :p_ci_builds, :scoped_user_id, :bigint, if_not_exists: true
      add_column :p_ci_builds, :timeout, :integer, if_not_exists: true
      add_column :p_ci_builds, :timeout_source, :integer, limit: 2, if_not_exists: true
      add_column :p_ci_builds, :exit_code, :integer, limit: 2, if_not_exists: true
      add_column :p_ci_builds, :debug_trace_enabled, :boolean, if_not_exists: true
      add_column :p_ci_builds, :expanded_environment_name, :text, if_not_exists: true
      add_column :p_ci_builds, :downstream_errors, :text, if_not_exists: true
    end

    add_text_limit :p_ci_builds, :expanded_environment_name, 255, constraint_name: :check_627d41f639, validate: false
    add_text_limit :p_ci_builds, :downstream_errors, 255, constraint_name: :check_66defbe4e1, validate: false
  end

  def down
    with_lock_retries do
      remove_column :p_ci_builds, :scoped_user_id, if_exists: true
      remove_column :p_ci_builds, :timeout, if_exists: true
      remove_column :p_ci_builds, :timeout_source, if_exists: true
      remove_column :p_ci_builds, :exit_code, if_exists: true
      remove_column :p_ci_builds, :debug_trace_enabled, if_exists: true
      remove_column :p_ci_builds, :expanded_environment_name, if_exists: true
      remove_column :p_ci_builds, :downstream_errors, if_exists: true
    end
  end
  # rubocop:enable Migration/PreventAddingColumns
end
