# frozen_string_literal: true

# This migration will never run on .com or Self hosted but only on Dedicated.
# So, we can run it as regular migration instead of background migration.
class MarkAdminBotRunnersAsHostedOnDedicated < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  milestone '17.10'

  def up
    return unless dedicated_instance?

    Gitlab::Database::QueryAnalyzers::PreventCrossDatabaseModification
    .allow_cross_database_modification_within_transaction(
      url: 'https://gitlab.com/gitlab-com/gl-infra/gitlab-dedicated/team/-/work_items/7719'
    ) do
      admin_bot = find_admin_bot

      break unless admin_bot

      Ci::Runner.where(creator_id: admin_bot.id).find_each(batch_size: 100) do |runner|
        Ci::HostedRunner.find_or_create_by!(runner_id: runner.id)
      end
    end
  end

  def down
    # no-op since we can safely re-run the migration if it fails in between.
  end

  private

  def dedicated_instance?
    ApplicationSetting.current.gitlab_dedicated_instance?
  end

  def find_admin_bot
    Users::Internal.admin_bot
  end
end
