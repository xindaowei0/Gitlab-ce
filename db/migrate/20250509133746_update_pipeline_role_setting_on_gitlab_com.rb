# frozen_string_literal: true

class UpdatePipelineRoleSettingOnGitlabCom < Gitlab::Database::Migration[2.3]
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '18.0'

  def up
    return unless Gitlab.com?

    execute <<-SQL
      UPDATE application_settings
      SET pipeline_variables_disabled = true
    SQL
  end

  def down
    return unless Gitlab.com?

    execute <<-SQL
      UPDATE application_settings
      SET pipeline_variables_disabled = false
    SQL
  end
end
