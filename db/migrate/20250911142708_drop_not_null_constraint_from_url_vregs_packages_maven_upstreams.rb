# frozen_string_literal: true

class DropNotNullConstraintFromUrlVregsPackagesMavenUpstreams < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  TABLE_NAME = :virtual_registries_packages_maven_upstreams

  def up
    change_column_null TABLE_NAME, :url, true
  end

  def down
    change_column_null TABLE_NAME, :url, false
  end
end
