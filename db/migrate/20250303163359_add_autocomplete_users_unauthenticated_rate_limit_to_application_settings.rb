# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddAutocompleteUsersUnauthenticatedRateLimitToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :application_settings, :autocomplete_users_unauthenticated_limit, :integer, default: 100, null: false
  end
end
