# frozen_string_literal: true

class AddNotValidFkToOrganizationUsersOrganizations < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :organization_users, :organizations, column: :organization_id, on_delete: :cascade,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :organization_users, column: :organization_id
    end
  end
end
