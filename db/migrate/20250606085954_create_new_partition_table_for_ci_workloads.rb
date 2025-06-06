# frozen_string_literal: true

class CreateNewPartitionTableForCiWorkloads < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def up
    connection.execute(<<~SQL)
      CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_workloads_104
      PARTITION OF p_ci_workloads
      FOR VALUES IN (104);
    SQL
  end

  def down
    connection.execute(<<~SQL)
      DROP TABLE IF EXISTS gitlab_partitions_dynamic.ci_workloads_104;
    SQL
  end
end
