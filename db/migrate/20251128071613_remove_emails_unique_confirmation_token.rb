# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveEmailsUniqueConfirmationToken < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.7'

  INDEX_NAME = 'index_emails_on_confirmation_token'

  def up
    remove_concurrent_index :emails, :confirmation_token, name: INDEX_NAME
  end

  def down
    add_concurrent_index :emails, :confirmation_token, unique: true, name: INDEX_NAME
  end
end
