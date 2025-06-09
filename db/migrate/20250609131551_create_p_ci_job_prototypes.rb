# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreatePCiJobPrototypes < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '18.1'

  TABLE_NAME = :p_ci_job_prototypes
  UNIQUE_INDEX = :index_ci_job_prototypes_on_partition_id_and_checksum

  def up
    create_table TABLE_NAME, primary_key: [:id, :partition_id], options: 'PARTITION BY LIST (partition_id)', if_not_exists: true do |t|
      t.bigserial :id, null: false
      t.bigint :partition_id, null: false
      t.bigint :project_id, null: false
      # POC NOTES: I did not include interruptible, secrets, id_tokens as separate columns
      # I first want to see if they are really needed long term and if they really need to
      # be indexed.
      # This includes also `yaml_variables`
      t.jsonb :config, default: {}, null: false # renaming from `options` so we can more transparently see provenance of data
      t.text :checksum, limit: 255, null: false
      t.timestamps null: false
    end

    add_concurrent_partitioned_index(TABLE_NAME, [:partition_id, :project_id, :checksum], unique: true, name: UNIQUE_INDEX)

    # TODO: need to do the proper partitioning steps
    with_lock_retries do
      connection.execute(<<~SQL)
        LOCK TABLE ONLY #{TABLE_NAME} IN ACCESS EXCLUSIVE MODE;
      SQL

      connection.execute(<<~SQL)
        CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_job_prototypes_100
          PARTITION OF #{TABLE_NAME}
          FOR VALUES IN (100);
      SQL
    end
  end

  def down
    remove_concurrent_partitioned_index_by_name(TABLE_NAME, UNIQUE_INDEX)

    drop_table TABLE_NAME
  end
end
