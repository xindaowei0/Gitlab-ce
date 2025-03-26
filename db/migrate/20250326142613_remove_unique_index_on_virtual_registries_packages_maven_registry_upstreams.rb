# frozen_string_literal: true

class RemoveUniqueIndexOnVirtualRegistriesPackagesMavenRegistryUpstreams < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  INDEX_NAME = 'virtual_reg_packages_maven_reg_upstreams_on_unique_reg_ids'

  def up
    remove_concurrent_index :virtual_registries_packages_maven_registry_upstreams, :registry_id, name: INDEX_NAME
  end

  def down
    add_concurrent_index :virtual_registries_packages_maven_registry_upstreams, :registry_id, name: INDEX_NAME
  end
end
