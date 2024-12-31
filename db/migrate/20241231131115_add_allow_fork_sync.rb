# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddAllowForkSync < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    add_column :protected_branches, :allow_fork_sync, :boolean, default: false, null: false
  end
end
