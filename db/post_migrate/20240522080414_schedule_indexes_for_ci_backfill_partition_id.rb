# frozen_string_literal: true

class ScheduleIndexesForCiBackfillPartitionId < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  disable_ddl_transaction!

  METADATA = [
    {
      table: :ci_pipeline_messages,
      name: :tmp_index_ci_pipelines_on_project_id_and_pipeline_id,
      columns: [:id, :pipeline_id]
    }
  ]

  def up
    METADATA.each do |definition|
      table, name, columns = definition.values_at(:table, :name, :columns)
      prepare_async_index(table, columns, name: name)
    end
  end

  def down
    METADATA.each do |definition|
      table, name, columns = definition.values_at(:table, :name, :columns)
      unprepare_async_index(table, columns, name: name)
    end
  end
end
