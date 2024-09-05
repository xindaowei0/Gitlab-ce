# frozen_string_literal: true

class UpdateSbomComponentVersions < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_sec

  milestone '17.4'

  class SbomComponentVersion < MigrationRecord
    self.table_name = "sbom_component_versions"
  end

  def up
    # no-op
  end

  def down
    SbomComponentVersion.where.not(organization_id: 1).delete_all
  end
end
