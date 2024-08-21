# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddMergeCommitWhenSquashingToProjectSettings < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def change
    add_column :project_settings, :merge_commit_when_squashing, :boolean, default: true, null: false
  end
end
