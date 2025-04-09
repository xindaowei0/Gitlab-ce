# frozen_string_literal: true

class AddLdapAdminRoleLinkAdminRoleFk < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    add_concurrent_foreign_key :ldap_admin_role_links, :admin_roles, column: :member_role_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :ldap_admin_role_links, column: :member_role_id
    end
  end
end
