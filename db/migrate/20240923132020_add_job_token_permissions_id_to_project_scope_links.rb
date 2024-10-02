# frozen_string_literal: true

class AddJobTokenPermissionsIdToProjectScopeLinks < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  disable_ddl_transaction!

  INDEX_NAME = 'i_ci_job_token_project_scope_links_on_job_token_permission_id'

  def up
    add_column :ci_job_token_project_scope_links, :job_token_permission_id, :bigint, if_not_exists: true

    add_concurrent_index :ci_job_token_project_scope_links, :job_token_permission_id, name: INDEX_NAME

    add_concurrent_foreign_key :ci_job_token_project_scope_links, :ci_job_token_permissions,
      column: :job_token_permission_id, on_delete: :nullify
  end

  def down
    remove_concurrent_index_by_name :ci_job_token_project_scope_links, INDEX_NAME
    remove_foreign_key_if_exists :ci_job_token_project_scope_links, column: :job_token_permission_id

    with_lock_retries do
      remove_column :ci_job_token_project_scope_links, :job_token_permission_id, if_exists: true
    end
  end
end
