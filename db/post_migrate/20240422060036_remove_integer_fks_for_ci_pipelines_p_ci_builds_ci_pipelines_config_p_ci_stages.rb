# frozen_string_literal: true

class RemoveIntegerFksForCiPipelinesPCiBuildsCiPipelinesConfigPCiStages < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.0'
  disable_ddl_transaction!

  TABLE = :ci_pipelines

  FOREIGN_KEYS = [
    {
      source_table: :ci_pipelines,
      name: :fk_262d4c2d19_tmp,
      column: [:auto_canceled_by_id],
      on_delete: :nullify
    },
    {
      source_table: :ci_pipeline_chat_data,
      name: :fk_64ebfab6b3_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_sources_pipelines,
      name: :fk_d4e29af7d7_tmp,
      column: [:source_pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_sources_pipelines,
      name: :fk_e1bad85861_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_sources_projects,
      name: :fk_rails_10a1eb379a_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipeline_metadata,
      name: :fk_rails_50c1e9ea10_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipeline_messages,
      name: :fk_rails_8d3b04e3e1_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipelines_config,
      name: :fk_rails_906c9a2533_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_pipeline_artifacts,
      name: :fk_rails_a9e811a466_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :ci_daily_build_group_report_results,
      name: :fk_rails_ee072d13b3_tmp,
      column: [:last_pipeline_id],
      on_delete: :cascade
    }
  ]

  P_FOREIGN_KEYS = [
    {
      source_table: :p_ci_builds,
      name: :fk_87f4cefcda_tmp,
      column: [:upstream_pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :p_ci_builds,
      name: :fk_d3130c9a7f_tmp,
      column: [:commit_id],
      on_delete: :cascade
    },
    {
      source_table: :p_ci_builds,
      name: :fk_a2141b1522_tmp,
      column: [:auto_canceled_by_id],
      on_delete: :nullify
    },
    {
      source_table: :p_ci_pipeline_variables,
      name: :fk_f29c5f4380_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    },
    {
      source_table: :p_ci_stages,
      name: :fk_fb57e6cc56_tmp,
      column: [:pipeline_id],
      on_delete: :cascade
    }
  ]

  def up
    (FOREIGN_KEYS + P_FOREIGN_KEYS).each do |fk_metadata|
      with_lock_retries(raise_on_exhaustion: true) do
        remove_foreign_key_if_exists(
          fk_metadata[:source_table], TABLE,
          name: old_name(fk_metadata[:name]), reverse_lock_order: true
        )
      end
    end
  end

  def down
    FOREIGN_KEYS.each do |fk_metadata|
      add_concurrent_foreign_key(
        fk_metadata[:source_table], TABLE,
        **integer_options(fk_metadata.slice(:name, :column, :on_delete))
      )

      add_concurrent_foreign_key(
        fk_metadata[:source_table], TABLE,
        **bigint_options(fk_metadata.slice(:name, :column, :on_delete))
      )
    end

    P_FOREIGN_KEYS.each do |fk_metadata|
      add_concurrent_partitioned_foreign_key(
        fk_metadata[:source_table], TABLE,
        **integer_options(fk_metadata.slice(:name, :column, :on_delete))
      )

      add_concurrent_partitioned_foreign_key(
        fk_metadata[:source_table], TABLE,
        **bigint_options(fk_metadata.slice(:name, :column, :on_delete))
      )
    end
  end

  private

  def old_name(name)
    name.to_s.gsub('_tmp', '')
  end

  def integer_options(config_options)
    { target_column: [:id], reverse_lock_order: true, validate: true }
      .merge(config_options)
      .tap { |opts| opts[:name] = old_name(opts[:name]) }
  end

  def bigint_options(config_options)
    { target_column: [:id_convert_to_bigint], reverse_lock_order: true, validate: true }
      .merge(config_options)
  end
end
