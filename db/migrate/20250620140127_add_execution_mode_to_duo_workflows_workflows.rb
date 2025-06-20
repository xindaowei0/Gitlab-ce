# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddExecutionModeToDuoWorkflowsWorkflows < Gitlab::Database::Migration[2.3]
  milestone '18.2'

  def change
    add_column :duo_workflows_workflows, :execution_mode, :integer, limit: 2
  end
end
