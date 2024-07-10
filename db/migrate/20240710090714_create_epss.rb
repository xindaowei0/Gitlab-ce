# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateEpss < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def change
    create_table :epss do |t|
      t.text :cve, limit: 24, null: false
      t.float :score, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
