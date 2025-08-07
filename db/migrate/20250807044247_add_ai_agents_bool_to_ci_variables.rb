# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddAiAgentsBoolToCiVariables < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def change
    add_column :ci_variables, :allow_in_ai_agents, :boolean, null: false, default: false
    add_column :ci_group_variables, :allow_in_ai_agents, :boolean, null: false, default: false
  end
end
