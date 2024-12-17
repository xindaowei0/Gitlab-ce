# frozen_string_literal: true

class CreateCiProjectsWithPipelineVariables < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    create_table(:ci_projects_with_pipeline_variables, if_not_exists: true) do |t| # rubocop:disable Migration/EnsureFactoryForTable -- factory at ci/project_with_pipeline_variable.rb
      t.bigint :project_id, null: false

      t.index :project_id, unique: true
    end
  end
end
