# frozen_string_literal: true

class RemoveIdxExpireAtJobIdOnCiJobArtifacts < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '18.0'

  disable_ddl_transaction!

  TABLE_NAME = :p_ci_job_artifacts
  INDEX_COLUMNS = [:expire_at, :job_id]
  INDEX_DEFINITION = 'CREATE _ btree (expire_at, job_id)'
  PARENT_INDEX_NAME_0 = "#{TABLE_NAME}_expire_at_job_id_idx"
  PARENT_INDEX_NAME_1 = "#{TABLE_NAME}_expire_at_job_id_idx1"
  FIRST_PARTITION_NAME = 'ci_job_artifacts'
  FIRST_PARTITION_INDEX_NAME = 'index_ci_job_artifacts_on_expire_at_and_job_id'

  # This index has a different name on Production and possibly on other instances. It will either
  # be PARENT_INDEX_NAME_0 or PARENT_INDEX_NAME_1. So we must find it based on definition.
  # See https://gitlab.com/gitlab-org/gitlab/-/issues/520213#note_2450943371.
  def up
    indexes_by_definition = indexes_by_definition_for_table(TABLE_NAME)
    parent_index_name = indexes_by_definition[INDEX_DEFINITION]

    if parent_index_name.nil?
      Gitlab::AppLogger.warn "Index not removed because it doesn't exist (this may be due to an aborted " \
        "migration or similar): table_name: #{TABLE_NAME}, index_definition: #{INDEX_DEFINITION}"

      return
    end

    remove_concurrent_partitioned_index_by_name TABLE_NAME, parent_index_name
  end

  # This will restore the original parent and child index names based on what indexes already exist
  def down
    parent_index_name = index_name_exists?(TABLE_NAME, PARENT_INDEX_NAME_1) ? PARENT_INDEX_NAME_0 : PARENT_INDEX_NAME_1
    index_name_suffix = parent_index_name.delete_prefix("#{TABLE_NAME}_")

    if index_name_exists?(TABLE_NAME, parent_index_name)
      # This means both parent index names exist
      Gitlab::AppLogger.warn "Index not created because it already exists (this may be due to an aborted " \
        "migration or similar): table_name: #{TABLE_NAME}, index_name: #{parent_index_name}"

      return
    end

    # We first add the index to each partition and then add the index to the parent table
    find_partitioned_table(TABLE_NAME).postgres_partitions.order(:name).each do |partition|
      partition_index_name = if partition.name == FIRST_PARTITION_NAME
                               FIRST_PARTITION_INDEX_NAME
                             else
                               "#{partition.name}_#{index_name_suffix}"
                             end

      add_concurrent_index(partition.identifier, INDEX_COLUMNS, { name: partition_index_name, allow_partition: true })
    end

    # rubocop: disable Migration/WithLockRetriesDisallowedMethod -- Postgres does not support concurrently building indexes on partitioned tables
    # rubocop: disable Migration/AddIndex -- This is a fast operation since the parent partitioned table doesn't actually have any data
    with_lock_retries do
      add_index(TABLE_NAME, INDEX_COLUMNS, name: parent_index_name)
    end
    # rubocop: enable Migration/AddIndex
    # rubocop: enable Migration/WithLockRetriesDisallowedMethod
  end
end
