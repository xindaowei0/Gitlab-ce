# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CapWorkspacesMaxTerminationToOneYear < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.3'
  # NOTE: see the following issue for the reasoning behind this value being the hard maximum termination limit:
  #      https://gitlab.com/gitlab-org/gitlab/-/issues/471994
  TERMINATION_LIMIT = 8760

  def up
    execute(<<~SQL)
      UPDATE workspaces
      SET max_hours_before_termination = #{TERMINATION_LIMIT}
      WHERE max_hours_before_termination > #{TERMINATION_LIMIT}
    SQL
  end

  def down
    # no-op
  end
end
