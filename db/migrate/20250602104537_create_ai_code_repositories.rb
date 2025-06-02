# frozen_string_literal: true

class CreateAiCodeRepositories < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '18.1'

  TABLE_NAME = :p_ai_code_repositories
  PARTITION_SIZE = 2_000_000

  def up
    with_lock_retries do
      create_table TABLE_NAME,
        options: 'PARTITION BY RANGE (root_namespace_id)',
        primary_key: [:id, :root_namespace_id], if_not_exists: true do |t|
        t.bigserial :id, null: false
        t.bigint :root_namespace_id, null: false
        t.bigint :project_id, null: false, index: false
        t.bigint :ai_code_enabled_namespace_id, null: true, index: false
        t.bigint :connection_id, null: false, index: false
        t.bigint :project_identifier, null: false
        t.jsonb :metadata, null: false, default: {}
        t.text :last_commit, limit: 64
        t.integer :state, limit: 2, default: 0, null: false, index: false
        t.datetime_with_timezone :indexed_at
        t.timestamps_with_timezone null: false

        t.index [:project_id, :connection_id, :root_namespace_id], unique: true,
          name: 'idx_unique_ai_code_repository_connection'
        t.index [:connection_id, :state], name: 'idx_ai_code_repositories_on_connection_id_and_state'
      end
    end

    create_partitions

    # rubocop:disable Migration/AddConcurrentForeignKey -- can't use concurrent foreign key on partitioned table
    add_foreign_key TABLE_NAME, :projects, column: :project_id, on_delete: :nullify
    add_foreign_key TABLE_NAME, :namespaces, column: :root_namespace_id, on_delete: :nullify
    add_foreign_key TABLE_NAME, :ai_code_enabled_namespaces, column: :ai_code_enabled_namespace_id, on_delete: :nullify
    # rubocop:enable Migration/AddConcurrentForeignKey
  end

  def down
    drop_table TABLE_NAME
  end

  private

  def create_partitions
    min_id = Namespace.connection
      .select_value("select min_value from pg_sequences where sequencename = 'namespaces_id_seq'") || 1

    max_id = Gitlab::Database::QueryAnalyzers::RestrictAllowedSchemas.with_suppressed do
      Gitlab::Database::QueryAnalyzers::GitlabSchemasValidateConnection.with_suppressed do
        define_batchable_model('namespaces', connection: connection).maximum(:id) || min_id
      end
    end

    create_int_range_partitions(TABLE_NAME, PARTITION_SIZE, min_id, max_id)
  end
end
