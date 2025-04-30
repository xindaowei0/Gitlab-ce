# frozen_string_literal: true

class BackfillIntegrationsOrganizationId < Gitlab::Database::Migration[2.3]
  milestone '18.0'
  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell
  disable_ddl_transaction!

  class Integration < MigrationRecord
    include EachBatch

    self.table_name = 'integrations'
  end

  def up
    Integration.where(instance: true, organization_id: nil).each_batch do |integrations|
      integrations.update_all(organization_id: 1)
    end
  end

  def down
    # no-op
  end
end
