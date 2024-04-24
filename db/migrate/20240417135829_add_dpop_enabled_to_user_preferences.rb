# frozen_string_literal: true

class AddDpopEnabledToUserPreferences < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def change
    add_column :user_preferences, :dpop_enabled, :boolean, default: false
  end
end
