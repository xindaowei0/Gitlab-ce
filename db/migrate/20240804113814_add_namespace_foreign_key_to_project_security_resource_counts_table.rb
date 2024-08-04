# frozen_string_literal: true

class AddNamespaceForeignKeyToProjectSecurityResourceCountsTable < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.3'

  def up
    add_concurrent_foreign_key :project_security_resource_counts,
      :namespaces, column: :namespace_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :project_security_resource_counts, column: :namespace_id
    end
  end
end
