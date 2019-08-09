# frozen_string_literal: true

class AddProjectsSortingFieldToUserPreferences < ActiveRecord::Migration[5.2]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  def up
    add_column :user_preferences, :projects_sort, :string
  end

  def down
    remove_column :user_preferences, :projects_sort
  end
end
