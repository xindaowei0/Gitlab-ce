# frozen_string_literal: true

class MakeUpstreamIdNullableOnVregPackagesMavenRegistryUpstreams < Gitlab::Database::Migration[2.3]
  milestone '18.8'

  TABLE_NAME = :virtual_registries_packages_maven_registry_upstreams

  def up
    change_column_null TABLE_NAME, :upstream_id, true
  end

  def down
    # not reverting `change_column_null` in down as this operation would need prior data cleanup
  end
end
