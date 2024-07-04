# frozen_string_literal: true

class CreateIndexPurlTypeAndPackageNameOnAffectedPackages < Gitlab::Database::Migration[2.2]
  INDEX_NAME = 'index_purl_type_package_name_on_pm_affected_packages'
  disable_ddl_transaction!
  milestone '17.2'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
  def up
    add_concurrent_index(:pm_affected_packages, [:purl_type, :package_name], name: INDEX_NAME)
  end

  def down
    remove_concurrent_index_by_name(:pm_affected_packages, INDEX_NAME)
  end
end
