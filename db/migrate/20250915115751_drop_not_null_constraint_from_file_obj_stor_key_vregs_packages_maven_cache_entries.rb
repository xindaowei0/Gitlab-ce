# frozen_string_literal: true

class DropNotNullConstraintFromFileObjStorKeyVregsPackagesMavenCacheEntries < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  TABLE_NAME = :virtual_registries_packages_maven_cache_entries

  def up
    change_column_null TABLE_NAME, :file, true
    change_column_null TABLE_NAME, :object_storage_key, true
  end

  def down
    change_column_null TABLE_NAME, :object_storage_key, false
    change_column_null TABLE_NAME, :file, false
  end
end
