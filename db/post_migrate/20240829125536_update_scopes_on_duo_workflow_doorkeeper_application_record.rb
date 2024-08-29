# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class UpdateScopesOnDuoWorkflowDoorkeeperApplicationRecord < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.4'

  APPLICATION_NAME = 'GitLab Duo Workflow'
  APPLICATION_OLD_SCOPES = 'ai_workflows'
  APPLICATION_NEW_SCOPES = 'ai_workflows read_repository write_repository'

  def up
    return unless Gitlab.com?

    update_column_in_batches(:oauth_applications, :scopes, APPLICATION_NEW_SCOPES) do |table, query|
      query.where(table[:name].eq(APPLICATION_NAME))
           .where(table[:scopes].eq(APPLICATION_OLD_SCOPES))
    end
  end

  def down
    return unless Gitlab.com?

    update_column_in_batches(:oauth_applications, :scopes, APPLICATION_OLD_SCOPES) do |table, query|
      query.where(table[:name].eq(APPLICATION_NAME))
           .where(table[:scopes].eq(APPLICATION_NEW_SCOPES))
    end
  end
end
