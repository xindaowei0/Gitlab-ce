# frozen_string_literal: true

class CreatePartitionsForAuditEventTables < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  disable_ddl_transaction!

  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  FROM_TO_REGEXP = /FOR VALUES FROM \('?(?<from>.+)'?\) TO \('?(?<to>.+)'?\)/
  def up
    result = execute <<~SQL
      SELECT *
      FROM postgres_partitions
      WHERE parent_identifier = 'public.audit_events'
      ORDER BY oid
      LIMIT 1;
    SQL

    oldest_partition = result.first

    max_date = Date.today.next_month

    min_date = if oldest_partition.present?
                 matches = oldest_partition["condition"].match(FROM_TO_REGEXP)
                 matches[:to].to_date
               else
                 max_date.prev_month
               end

    create_daterange_partitions(:user_audit_events, "created_at", min_date, max_date)
    create_daterange_partitions(:group_audit_events, "created_at", min_date, max_date)
    create_daterange_partitions(:project_audit_events, "created_at", min_date, max_date)
    create_daterange_partitions(:instance_audit_events, "created_at", min_date, max_date)
  end

  def down
    drop_partition(:user_audit_events)
    drop_partition(:group_audit_events)
    drop_partition(:project_audit_events)
    drop_partition(:instance_audit_events)
  end

  def drop_partition(table_name)
    result = execute <<-SQL
              SELECT * FROM postgres_partitions
              WHERE parent_identifier = 'public.#{table_name}';
    SQL

    result.to_a.each do |partition|
      execute("DROP TABLE #{partition['identifier']}")
    end
  end
end
