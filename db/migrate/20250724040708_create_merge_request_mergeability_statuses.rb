# frozen_string_literal: true

class CreateMergeRequestMergeabilityStatuses < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '18.3'

  TABLE_NAME = :merge_requests_mergeability_statuses
  SOURCE_TABLE_NAME = 'merge_requests'
  PARTITION_SIZE = 100_000_000
  MIN_ID = 1

  def up
    create_table TABLE_NAME, id: false, options: 'PARTITION BY RANGE (merge_request_id)' do |t|
      t.bigint :merge_request_id, null: false, primary_key: true, default: nil, index: false
      t.bigint :project_id, null: false, index: true
      t.datetime_with_timezone :prepared_at
      t.timestamps_with_timezone null: false
      t.column :status, :smallint, null: false, default: 0
    end

    create_partitions
  end

  def down
    drop_table TABLE_NAME
  end

  private

  def create_partitions
    max_id = Gitlab::Database::QueryAnalyzers::RestrictAllowedSchemas.with_suppressed do
      Gitlab::Database::QueryAnalyzers::GitlabSchemasValidateConnection.with_suppressed do
        define_batchable_model(SOURCE_TABLE_NAME, connection: connection).maximum(:id) || MIN_ID
      end
    end

    create_int_range_partitions(TABLE_NAME, PARTITION_SIZE, MIN_ID, max_id)
  end
end
