# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddMaxHoursBeforeTerminationLimitToWorkspaces < Gitlab::Database::Migration[2.2]
  milestone '17.3'
  # NOTE: see the following issue for the reasoning behind this value being the hard maximum termination limit:
  #      https://gitlab.com/gitlab-org/gitlab/-/issues/471994
  TERMINATION_LIMIT = 8760
  CONSTRAINT_NAME = 'check_max_hours_before_termination_limit_less_than_pat_expiry'

  disable_ddl_transaction!
  def up
    add_column :workspaces, :max_hours_before_termination_limit, :smallint, default: TERMINATION_LIMIT,
      null: false

    add_check_constraint :remote_development_agent_configs,
      "max_hours_before_termination_limit <= #{TERMINATION_LIMIT}", CONSTRAINT_NAME

    add_check_constraint :workspaces, "max_hours_before_termination_limit <= #{TERMINATION_LIMIT}", CONSTRAINT_NAME
  end

  def down
    remove_check_constraint :workspaces, CONSTRAINT_NAME

    remove_check_constraint :remote_development_agent_configs, CONSTRAINT_NAME

    remove_column :workspaces, :max_hours_before_termination_limit
  end
end
