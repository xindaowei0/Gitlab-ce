# frozen_string_literal: true

class RemoveLdapAdminRoleLinkMemberRoleFk < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  disable_ddl_transaction!

  FOREIGN_KEY_NAME_MEMBER_ROLES = "fk_rails_5d208a83e7"

  def up
    with_lock_retries do
      remove_foreign_key_if_exists(:ldap_admin_role_links, :member_roles,
        column: :member_role_id, on_delete: :cascade, name: FOREIGN_KEY_NAME_MEMBER_ROLES)
    end
  end

  def down
    add_concurrent_foreign_key(:ldap_admin_role_links, :member_roles,
      name: FOREIGN_KEY_NAME_MEMBER_ROLES, column: :member_role_id,
      on_delete: :cascade)
  end
end
