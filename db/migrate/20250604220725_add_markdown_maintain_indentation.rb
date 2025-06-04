# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddMarkdownMaintainIndentation < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    add_column :user_preferences, :markdown_maintain_indentation, :boolean, default: false, null: false
  end
end
