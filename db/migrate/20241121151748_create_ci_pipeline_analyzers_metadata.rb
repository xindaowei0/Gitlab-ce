# frozen_string_literal: true

class CreateCiPipelineAnalyzersMetadata < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.7'

  disable_ddl_transaction!

  def up
    create_table(:p_ci_pipeline_analyzers_metadata,
      primary_key: [:id, :partition_id],
      options: 'PARTITION BY LIST (partition_id)',
      if_not_exists: true
    ) do |t|
      t.bigserial :id, null: false
      t.bigint :project_id, null: false, index: true
      t.bigint :pipeline_id, null: false
      t.bigint :build_id, null: true
      t.text :build_name, null: false
      t.jsonb :reports, null: false, default: {}
      t.jsonb :results, null: false, default: {}
      t.bigint :partition_id, null: false

      t.timestamps_with_timezone null: false
    end

    add_text_limit :p_ci_pipeline_analyzers_metadata, :build_name, 255
    add_concurrent_partitioned_foreign_key(
      :p_ci_pipeline_analyzers_metadata, :p_ci_pipelines,
      column: [:partition_id, :pipeline_id],
      target_column: [:partition_id, :id],
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true
    )

    add_concurrent_partitioned_foreign_key(
      :p_ci_pipeline_analyzers_metadata, :p_ci_builds,
      column: [:partition_id, :build_id],
      target_column: [:partition_id, :id],
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true
    )
  end

  def down
    drop_table :p_ci_pipeline_analyzers_metadata
  end
end
