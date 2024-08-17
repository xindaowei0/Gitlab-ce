# frozen_string_literal: true

class AddForeignKeysToImportMemberPlaceholderReferences < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :import_member_placeholder_references, :namespaces, column: :namespace_id,
      on_delete: :cascade
    add_concurrent_foreign_key :import_member_placeholder_references, :projects, column: :project_id,
      on_delete: :cascade
    add_concurrent_foreign_key :import_member_placeholder_references, :namespaces, column: :group_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :import_member_placeholder_references, column: :group_id
      remove_foreign_key :import_member_placeholder_references, column: :project_id
      remove_foreign_key :import_member_placeholder_references, column: :namespace_id
    end
  end
end
