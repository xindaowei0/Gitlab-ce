# frozen_string_literal: true

class MigrateNamespacesWithNonExistingOrgToDefaultOrg < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.8'

  DEFAULT_ORGANIZATION_ID = 1

  class Namespace < MigrationRecord
    include EachBatch

    self.table_name = 'namespaces'
  end

  class Organization < MigrationRecord
    self.table_name = 'organizations'
  end

  def up
    return if Gitlab.com?
    return unless Namespace.where.not(organization_id: DEFAULT_ORGANIZATION_ID).exists?

    organization_ids = Organization.select(:id)
    Namespace.where.not(organization_id: organization_ids).each_batch do |namespaces|
      namespaces.update_all(organization_id: DEFAULT_ORGANIZATION_ID)
    end
  end

  def down
    # no-op
  end
end
