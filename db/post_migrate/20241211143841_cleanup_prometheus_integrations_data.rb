# frozen_string_literal: true

class CleanupPrometheusIntegrationsData < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.7'

  BATCH_SIZE = 500

  class Integration < MigrationRecord
    self.table_name = 'integrations'

    include EachBatch
  end

  def up
    Integration.where(type_new: "Integrations::Prometheus").each_batch(of: BATCH_SIZE) do |batch|
      batch.delete_all
    end
  end

  def down
    # no-op
  end
end
