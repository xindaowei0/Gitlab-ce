# frozen_string_literal: true

class CleanupRecordsWithNullsFileObjStorKeyInVregsPackagesMavenCacheEntries < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.5'

  restrict_gitlab_migration gitlab_schema: :gitlab_main_org

  BATCH_SIZE = 1000

  class CacheEntry < MigrationRecord
    include EachBatch

    self.primary_key = %i[upstream_id relative_path status]
    self.table_name = 'virtual_registries_packages_maven_cache_entries'
  end

  def up
    # no-op - migration is required to allow a rollback of
    # `DropNotNullConstraintFromFileObjStorKeyVregsPackagesMavenCacheEntries`
  end

  def down
    CacheEntry.each_batch(of: BATCH_SIZE, column: :relative_path) do |relation|
      relation.where(file: nil).or(relation.where(object_storage_key: nil)).delete_all
    end
  end
end
