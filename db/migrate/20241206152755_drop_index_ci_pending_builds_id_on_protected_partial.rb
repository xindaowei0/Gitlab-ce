# frozen_string_literal: true

class DropIndexCiPendingBuildsIdOnProtectedPartial < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  disable_ddl_transaction!

  INDEX_NAME = 'index_ci_pending_builds_id_on_protected_partial'

  def up
    remove_concurrent_index_by_name :ci_pending_builds, INDEX_NAME
  end

  def down
    add_concurrent_index :ci_pending_builds, :id, name: INDEX_NAME, where: 'protected = true'
  end
end
