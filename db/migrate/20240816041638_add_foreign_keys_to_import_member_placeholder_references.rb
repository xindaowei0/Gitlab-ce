# frozen_string_literal: true

class AddForeignKeysToImportMemberPlaceholderReferences < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :import_placeholder_memberships, :namespaces, column: :namespace_id,
      on_delete: :cascade
    add_concurrent_foreign_key :import_placeholder_memberships, :projects, column: :project_id,
      on_delete: :cascade
    add_concurrent_foreign_key :import_placeholder_memberships, :namespaces, column: :group_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :import_placeholder_memberships, column: :group_id
      remove_foreign_key :import_placeholder_memberships, column: :project_id
      remove_foreign_key :import_placeholder_memberships, column: :namespace_id
    end
  end
end
