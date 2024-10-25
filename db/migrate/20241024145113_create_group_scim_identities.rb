# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateGroupScimIdentities < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.6'

  def change
    create_table :group_scim_identities, if_not_exists: true do |t|
      t.references :group, foreign_key: { to_table: :namespaces, on_delete: :cascade }, null: false
      t.references :user, index: false, foreign_key: { on_delete: :cascade }, null: false
      t.boolean :active, default: false
      t.text :extern_uid, limit: 255, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
