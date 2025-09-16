# frozen_string_literal: true

class CleanupRecordsWithNullUrlsInVregsPackagesMavenUpstreams < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.5'

  restrict_gitlab_migration gitlab_schema: :gitlab_main_org

  BATCH_SIZE = 1000

  class Upstream < MigrationRecord
    include EachBatch

    self.table_name = 'virtual_registries_packages_maven_upstreams'
  end

  class RegistryUpstream < MigrationRecord
    self.table_name = 'virtual_registries_packages_maven_registry_upstreams'
  end

  def up
    # no-op - migration is required to allow a rollback of `DropNotNullConstraintFromUrlVregsPackagesMavenUpstreams`
  end

  def down
    Upstream.each_batch(of: BATCH_SIZE) do |relation|
      Upstream.transaction do
        # delete upstreams
        relation.where(url: nil).delete_all

        # update registry positions
        subquery = RegistryUpstream
          .where(registry_id: relation.select(:registry_id))
          .select('id, ROW_NUMBER() OVER (PARTITION BY registry_id ORDER BY position ASC) as new_position')

        sql = <<~SQL
          UPDATE #{RegistryUpstream.table_name} ru
          SET position = sub.new_position
          FROM (#{subquery.to_sql}) sub
          WHERE ru.id = sub.id
          AND ru.position != sub.new_position
        SQL

        Upstream.connection.execute(sql)
      end
    end
  end
end
