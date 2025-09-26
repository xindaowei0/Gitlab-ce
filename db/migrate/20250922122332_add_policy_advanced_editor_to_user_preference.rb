# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddPolicyAdvancedEditorToUserPreference < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  def change
    add_column :user_preferences, :policy_advanced_editor, :boolean, default: false, null: false, if_not_exists: true
  end
end
