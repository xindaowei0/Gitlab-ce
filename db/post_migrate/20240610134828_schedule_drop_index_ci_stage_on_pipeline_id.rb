# frozen_string_literal: true

class ScheduleDropIndexCiStageOnPipelineId < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  disable_ddl_transaction!

  TABLE_NAME = :ci_stages
  INDEX_NAME = :index_ci_stages_on_pipeline_id

  def up
    prepare_async_index_removal(TABLE_NAME, :pipeline_id, name: INDEX_NAME)
  end

  def down
    unprepare_async_index(TABLE_NAME, :pipeline_id, name: INDEX_NAME)
  end
end
