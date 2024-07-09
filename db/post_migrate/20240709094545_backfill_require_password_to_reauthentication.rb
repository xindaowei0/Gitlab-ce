# frozen_string_literal: true

class BackfillRequirePasswordToReauthentication < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.2'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    # SELECT "project_settings"."project_id"
    # FROM "project_settings"
    # WHERE "project_settings"."require_reauthentication_to_approve" IS NULL
    # AND "project_settings"."project_id" >= <last cursor for in batches, row ommited on first query>
    # ORDER BY "project_settings"."project_id" ASC
    # LIMIT 1
    # OFFSET 100
    ProjectSetting.select(:project_id).where(require_reauthentication_to_approve: nil).each_batch(of: 100) do |batch|
      batch.each do |setting|
        # SELECT "projects"."require_password_to_approve"
        # FROM "projects"
        # WHERE "projects"."id" = <setting.project_id>
        password_state = Project.where(id: setting.project_id).pick(:require_password_to_approve)

        # no need to update if we would just be overwriting `nil` with `nil`
        next if password_state.nil?

        # UPDATE "project_settings"
        # SET "require_reauthentication_to_approve" = <password_state>
        # WHERE "project_settings"."project_id" = <setting.project_id>
        setting.update_columns require_reauthentication_to_approve: password_state
      end
    end
  end

  def down
    # no-op

    # Once data has been migrated it's unclear how to reverse to the previous state
  end
end
