# frozen_string_literal: true

class PrepareAsyncForeignKeysForCiPipelinePartitionIdPCiBuildsPCiStages < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.2'
  disable_ddl_transaction!

  TABLE = :ci_pipelines
  PARTITION_COLUMNS = [:partition_id]
  FOREIGN_KEYS = [
    {
      source_table: :ci_pipelines,
      name: :fk_14c0bfdecf,
      column: [:auto_canceled_by_id],
      on_delete: :nullify
    },
    {
      source_table: :ci_pipeline_chat_data,
      name: :fk_0ae219694d,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_sources_pipelines,
      name: :fk_095e0647de,
      column: [:source_pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_sources_pipelines,
      name: :fk_f66b421191,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_sources_projects,
      name: :fk_13370f2619,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipeline_metadata,
      name: :fk_dd832fe923,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipeline_messages,
      name: :fk_rails_8d3b04e3e1_p,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipelines_config,
      name: :fk_bfe5409afa,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipeline_artifacts,
      name: :fk_077d541de6,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_daily_build_group_report_results,
      name: :fk_dca8ceb4aa,
      column: [:last_pipeline_id],
      on_delete: :cascade
    }
  ]

  P_FOREIGN_KEYS = [
    {
      source_table: :p_ci_builds,
      name: :fk_rails_f0cdf1f493,
      column: [:upstream_pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :p_ci_builds,
      name: :fk_rails_d739f46384,
      column: [:commit_id],
      on_delete: :cascade
    },
    {
      source_table: :p_ci_builds,
      name: :fk_rails_7bf6601fd1,
      column: [:auto_canceled_by_id],
      on_delete: :nullify
    },
    {
      source_table: :p_ci_pipeline_variables,
      name: :fk_rails_507416c33a,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :p_ci_stages,
      name: :fk_rails_5d4d96d44b,
      column: [:pipeline_id],
      on_delete: :cascade
    }
  ]

  def up
    default_options(FOREIGN_KEYS).each do |fk|
      add_concurrent_foreign_key(fk[:source_table], TABLE, **fk.except(:source_table))
      prepare_async_foreign_key_validation(fk[:source_table], name: fk[:name])
    end

    default_options(P_FOREIGN_KEYS).each do |fk|
      add_concurrent_partitioned_foreign_key(fk[:source_table], TABLE, **fk.except(:source_table))
      prepare_partitioned_async_foreign_key_validation(fk[:source_table], name: fk[:name])
    end
  end

  def down
    primary_key_options(FOREIGN_KEYS).each do |fk|
      with_lock_retries do
        remove_foreign_key_if_exists(
          fk[:source_table], TABLE, **fk.slice(:name)
        )
      end
    end

    primary_key_options(P_FOREIGN_KEYS).each do |fk|
      Gitlab::Database::PostgresPartitionedTable.each_partition(fk[:source_table]) do |partition|
        with_lock_retries do
          remove_foreign_key_if_exists(
            partition.identifier, TABLE, **fk.slice(:name)
          )
        end
      end
    end
  end

  private

  def default_options(fks)
    fks.map do |fk|
      fk.merge(
        column: PARTITION_COLUMNS + fk[:column],
        target_column: [:partition_id, :id], reverse_lock_order: true, validate: false
      )
    end
  end

  def primary_key_options(fks)
    fks.map do |fk|
      fk.merge(
        column: PARTITION_COLUMNS + fk[:column],
        primary_key: [:partition_id, :id], reverse_lock_order: true
      )
    end
  end
end
