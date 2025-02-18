# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class SetDefaultUseWorkItemsViewToTrue < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.9'

  def up
    execute <<~SQL
      UPDATE user_preferences
      SET use_work_items_view = 't'
      WHERE use_work_items_view = 'f'
    SQL
  end

  def down
    # no-op
  end
end
