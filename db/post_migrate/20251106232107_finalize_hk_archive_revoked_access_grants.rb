# frozen_string_literal: true

class FinalizeHkArchiveRevokedAccessGrants < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main_org

  def up
    ensure_batched_background_migration_is_finished(
      job_class_name: 'ArchiveRevokedAccessGrants',
      table_name: :oauth_access_grants,
      column_name: :id,
      job_arguments: [],
      finalize: true
    )
  end

  def down; end
end
