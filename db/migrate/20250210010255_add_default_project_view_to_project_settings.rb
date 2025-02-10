# frozen_string_literal: true

class AddDefaultProjectViewToProjectSettings < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :project_settings, :default_project_view, :integer, default: 0, null: false, limit: 2
  end
end
