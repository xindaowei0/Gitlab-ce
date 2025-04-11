# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class ChangeProjectsAllowCompositeIdentitiesToRunPipelinesDefault < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    change_column_default(:project_ci_cd_settings, :allow_composite_identities_to_run_pipelines, from: false, to: true)
  end
end
