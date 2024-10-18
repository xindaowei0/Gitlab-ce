# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreatePiplUsersTable < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  enable_lock_retries!

  INDEX_NAME = "index_user_id_pipl_initial_compliance_email_sent_at"

  def up
    create_table :pipl_users, id: false do |t|
      t.references :user, primary_key: true, default: nil, index: false, foreign_key: { on_delete: :cascade }

      t.timestamps_with_timezone null: false
      t.datetime_with_timezone :pipl_compliance_initial_email_sent_at
      t.datetime_with_timezone :last_access_from_pipl_country_at
    end

    add_index :pipl_users,
      %i[user_id pipl_compliance_initial_email_sent_at],
      name: INDEX_NAME,
      unique: true
  end

  def down
    drop_table :pipl_users
  end
end
