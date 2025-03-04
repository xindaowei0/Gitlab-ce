# frozen_string_literal: true

class ScheduleDeletionExtraPartitionsWebHookLogs < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  EXTRA_PARTITIONS = [
    { name: 'web_hook_logs_202501', retention: 3.days },
    { name: 'web_hook_logs_202502', retention: 5.days }
  ]

  class PostgresqlDetachedPartition < MigrationRecord
    self.table_name = 'detached_partitions'
  end

  def up
    return unless should_run?

    EXTRA_PARTITIONS.each do |partition|
      PostgresqlDetachedPartition.create!(
        table_name: partition[:name],
        drop_after: partition[:retention].from_now
      )
    end
  end

  def down
    return unless should_run?

    partition_names = EXTRA_PARTITIONS.pluck(:name)
    PostgresqlDetachedPartition.where(table_name: partition_names).delete_all
  end

  private

  def should_run?
    Gitlab.com_except_jh?
  end
end
