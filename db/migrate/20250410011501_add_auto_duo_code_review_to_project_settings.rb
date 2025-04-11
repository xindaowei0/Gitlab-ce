# frozen_string_literal: true

class AddAutoDuoCodeReviewToProjectSettings < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def up
    add_column :project_settings, :auto_duo_code_review, :boolean, default: false, null: false
  end

  def down
    remove_column :project_settings, :auto_duo_code_review
  end
end
