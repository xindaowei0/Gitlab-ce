# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateGroupScimAuthTokens < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.6'

  def change
    create_table :group_scim_auth_access_tokens do |t|
      t.references :group, foreign_key: { to_table: :namespaces, on_delete: :cascade }, null: false
      t.binary :token_encrypted, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
