# frozen_string_literal: true

class AddDatabaseToApplicationSetting < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    add_column(:application_settings, :database, :jsonb, default: {}, null: false)
  end
end
