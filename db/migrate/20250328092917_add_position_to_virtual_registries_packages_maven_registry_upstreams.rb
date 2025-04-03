# frozen_string_literal: true

class AddPositionToVirtualRegistriesPackagesMavenRegistryUpstreams < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  TABLE_NAME = :virtual_registries_packages_maven_registry_upstreams

  def up
    add_column TABLE_NAME,
      :position,
      :integer,
      null: false,
      default: 1,
      limit: 2
  end

  def down
    remove_column TABLE_NAME, :position
  end
end
