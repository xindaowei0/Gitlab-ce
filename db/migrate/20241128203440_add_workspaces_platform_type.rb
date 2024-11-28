# frozen_string_literal: true

class AddWorkspacesPlatformType < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :workspaces, :platform_type, :smallint, default: 0, null: false
  end
end
