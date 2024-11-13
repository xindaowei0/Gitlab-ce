# frozen_string_literal: true

class TestUpdatingAuditEvents < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  BATCH_SIZE = 5000

  def up
    partition_identifiers.each do |identifier|
      each_batch_range(identifier, of: BATCH_SIZE, column: :id) do |min, max|
        execute(<<~SQL)
          UPDATE #{identifier}
          SET entity_type = 'Gitlab::Audit::InstanceScope'
          WHERE entity_type = 'Namespaces::UserNamespace'
          AND #{identifier}.id BETWEEN #{min} AND #{max}
        SQL
      end
    end
  end

  def down
    # no-op
  end

  private

  def partition_identifiers
    ::Gitlab::Database::PostgresPartition.for_parent_table(:audit_events).map(&:identifier)
  end
end
