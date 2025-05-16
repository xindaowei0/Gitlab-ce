# frozen_string_literal: true

class DropOrganizationUserAliases < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    drop_table :organization_user_aliases do
      t.belongs_to :organization, null: false, index: false
      t.belongs_to :user, null: false

      t.string :username, null: false
      t.string :display_name

      t.timestamps_with_timezone null: false

      t.index [:organization_id, :user_id], unique: true,
        name: :unique_organization_user_alias_organization_id_user_id
      t.index [:organization_id, :username], unique: true,
        name: :unique_organization_user_alias_organization_id_username
    end
  end
end
