# frozen_string_literal: true

class SwapCiPipelinesPkWithBigint < Gitlab::Database::Migration[2.2]
  include ::Gitlab::Database::MigrationHelpers::Swapping

  milestone '17.0'
  disable_ddl_transaction!

  TABLE = :ci_pipelines
  COLUMNS = { new: :id_convert_to_bigint, old: :id }
  TRIGGER_FUNCTION = :trigger_b2d852e1e2cb
  PRIMARY_KEY = {
    name: :ci_pipelines_pkey,
    new_index: {
      name: :index_ci_pipelines_on_id_convert_to_bigint,
      columns: [:id_convert_to_bigint],
      options: { unique: true }
    }
  }

  INDEXES = [
    {
      name: :idx_ci_pipelines_artifacts_locked_bigint,
      old_name: :idx_ci_pipelines_artifacts_locked,
      columns: [:ci_ref_id, :id_convert_to_bigint],
      options: { where: 'locked = 1' }
    },
    {
      name: :index_ci_pipelines_for_ondemand_dast_scans_bigint,
      old_name: :index_ci_pipelines_for_ondemand_dast_scans,
      columns: [:id_convert_to_bigint],
      options: { where: 'source = 13' }
    },
    {
      name: :index_ci_pipelines_on_ci_ref_id_and_more_bigint,
      old_name: :index_ci_pipelines_on_ci_ref_id_and_more,
      columns: [:ci_ref_id, :id_convert_to_bigint, :source, :status],
      options: { order: { id_convert_to_bigint: :desc }, where: 'ci_ref_id IS NOT NULL' }
    },
    {
      name: :index_ci_pipelines_on_pipeline_schedule_id_and_id_bigint,
      old_name: :index_ci_pipelines_on_pipeline_schedule_id_and_id,
      columns: [:pipeline_schedule_id, :id_convert_to_bigint]
    },
    {
      name: :index_ci_pipelines_on_project_id_and_id_desc_bigint,
      old_name: :index_ci_pipelines_on_project_id_and_id_desc,
      columns: [:project_id, :id_convert_to_bigint],
      options: { order: { id_convert_to_bigint: :desc } }
    },
    {
      name: :idx_ci_pipelines_on_project_id_and_ref_and_status_and_id_bigint,
      old_name: :index_ci_pipelines_on_project_id_and_ref_and_status_and_id,
      columns: [:project_id, :ref, :status, :id_convert_to_bigint]
    },
    {
      name: :index_ci_pipelines_on_project_id_and_ref_and_id_desc_bigint,
      old_name: :index_ci_pipelines_on_project_idandrefandiddesc,
      columns: [:project_id, :ref, :id_convert_to_bigint],
      options: { order: { id_convert_to_bigint: :desc } }
    },
    {
      name: :index_ci_pipelines_on_status_and_id_bigint,
      old_name: :index_ci_pipelines_on_status_and_id,
      columns: [:status, :id_convert_to_bigint]
    },
    {
      name: :idx_ci_pipelines_on_user_id_and_id_and_cancelable_status_bigint,
      old_name: :index_ci_pipelines_on_user_id_and_id_and_cancelable_status,
      columns: [:user_id, :id_convert_to_bigint],
      options: { where: "((status)::text = ANY (ARRAY[('running'::character varying)::text, ('waiting_for_resource'::character varying)::text, ('preparing'::character varying)::text, ('pending'::character varying)::text, ('created'::character varying)::text, ('scheduled'::character varying)::text]))" } # rubocop:disable Layout/LineLength -- Just too long
    },
    {
      name: :idx_ci_pipelines_on_user_id_and_user_not_verified_bigint,
      old_name: :index_ci_pipelines_on_user_id_and_id_desc_and_user_not_verified,
      columns: [:user_id, :id_convert_to_bigint],
      options: { order: { id_convert_to_bigint: :desc }, where: "failure_reason = 3" }
    }
  ]

  def up
    # rubocop:disable Migration/WithLockRetriesDisallowedMethod -- custom implementation
    with_lock_retries(raise_on_exhaustion: true) do
      swap
    end
    # rubocop:enable Migration/WithLockRetriesDisallowedMethod
  end

  def down
    # Recover the indexes and for the **integer** column `id_convert_to_bigint`
    recover_indexes

    # rubocop:disable Migration/WithLockRetriesDisallowedMethod -- custom implementation
    with_lock_retries(raise_on_exhaustion: true) do
      swap
    end
    # rubocop:enable Migration/WithLockRetriesDisallowedMethod

    # Recover the indexes and for the **bigint** column `id_convert_to_bigint`
    recover_indexes
  end

  private

  def swap
    swap_columns(TABLE, COLUMNS[:new], COLUMNS[:old])
    reset_trigger_function(TRIGGER_FUNCTION)
    swap_columns_default(TABLE, COLUMNS[:new], COLUMNS[:old])
    drop_constraint(TABLE, PRIMARY_KEY[:name])
    add_primary_key_using_index(TABLE, PRIMARY_KEY[:name], PRIMARY_KEY[:new_index][:name])
    INDEXES.each do |index_metadata|
      remove_index(TABLE, name: index_metadata[:old_name], if_exists: true) # rubocop:disable Migration/RemoveIndex -- remove the existing one before renaming
      rename_index(TABLE, index_metadata[:name], index_metadata[:old_name])
    end
  end

  def recover_indexes
    [PRIMARY_KEY[:new_index]].concat(INDEXES).each do |index_metadata|
      add_concurrent_index(
        TABLE, index_metadata[:columns],
        name: index_metadata[:name], **index_metadata.fetch(:options, {})
      )
    end
  end
end
