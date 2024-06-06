# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateAiTestingTermsAcceptances < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def change
    create_table :ai_testing_terms_acceptances do |t|
      t.datetime_with_timezone :created_at, null: false

      t.bigint :user_id, null: false
      t.text :user_email, null: false, limit: 255
    end
  end
end
