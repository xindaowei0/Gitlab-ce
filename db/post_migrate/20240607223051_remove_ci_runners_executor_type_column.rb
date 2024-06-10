# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveCiRunnersExecutorTypeColumn < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    remove_column :ci_runners, :executor_type
  end

  def down
    add_column :ci_runners, :executor_type, :smallint
  end
end
