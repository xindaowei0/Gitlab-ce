# frozen_string_literal: true

class AddTopicsPublicProjectsCount < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    add_column :topics, :public_projects_count, :bigint, null: false, default: 0
  end

  def down
    remove_column :topics, :public_projects_count
  end
end
