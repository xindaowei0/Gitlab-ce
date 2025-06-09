# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreatePCiJobInfos < Gitlab::Database::Migration[2.3]
  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  #
  # To disable transactions uncomment the following line and remove these
  # comments:
  disable_ddl_transaction!
  milestone '18.1'

  TABLE_NAME = :p_ci_job_infos

  def up
    # TODO: there may be more columns to add to this table.
    create_table TABLE_NAME, primary_key: [:job_id, :partition_id], options: 'PARTITION BY LIST (partition_id)', if_not_exists: true do |t|
      t.bigint :job_id, null: false
      t.bigint :partition_id, null: false
      t.bigint :project_id, null: false
      t.boolean :interruptible, index: true
      t.boolean :debug_trace_enabled
      t.integer :timeout
      t.integer :timeout_source, limit: 2
      t.integer :exit_code, limit: 2
      t.timestamps null: false
    end

    # TODO: need to do the proper partitioning steps
    with_lock_retries do
      connection.execute(<<~SQL)
        LOCK TABLE ONLY #{TABLE_NAME} IN ACCESS EXCLUSIVE MODE;
      SQL

      connection.execute(<<~SQL)
        CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_job_infos_100
          PARTITION OF #{TABLE_NAME}
          FOR VALUES IN (100);
      SQL
    end
  end

  def down
    drop_table TABLE_NAME
  end
end
