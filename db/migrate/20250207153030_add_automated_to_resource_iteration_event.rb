# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddAutomatedToResourceIterationEvent < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    add_column :resource_iteration_events, :automated, :boolean, null: false, default: false
  end
end
