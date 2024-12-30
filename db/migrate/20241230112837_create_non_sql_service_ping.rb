# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateNonSqlServicePing < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    create_table :non_sql_service_pings do |t| # rubocop:disable Migration/EnsureFactoryForTable -- factory name is non_sql_service_ping
      t.timestamps_with_timezone null: false
      t.datetime_with_timezone :recorded_at, null: false
      t.jsonb :payload, null: false
      t.belongs_to :organization, foreign_key: false, null: false

      t.index [:recorded_at], unique: true
    end
  end
end
