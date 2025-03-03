# frozen_string_literal: true

class AddAutocompleteUsersRateLimitToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :application_settings, :autocomplete_users_limit, :integer, default: 300, null: false
  end
end
