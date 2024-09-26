# frozen_string_literal: true

class RemoveObjectStorageKeyFromVirtualRegistriesPackagesMavenCachedResponses < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.5'

  def up
    with_lock_retries do
      remove_column :virtual_registries_packages_maven_cached_responses, :object_storage_key, if_exists: true
    end
  end

  def down
    with_lock_retries do
      add_column :virtual_registries_packages_maven_cached_responses, :object_storage_key, :text, if_not_exists: true
    end

    add_text_limit :virtual_registries_packages_maven_cached_responses, :object_storage_key, 1024
    add_not_null_constraint :virtual_registries_packages_maven_cached_responses, :object_storage_key
  end
end
