# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddUseWorkItemsViewToUserPreferences < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def change
    add_column :user_preferences, :use_work_items_view, :boolean, default: false, null: false
  end
end
