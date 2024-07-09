# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddSeatControlToNamespaceSettings < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '17.2'

  def change
    # Maybe small int?
    add_column :namespace_settings, :seat_control, :integer, default: 0, null: false
  end
end
