# frozen_string_literal: true

class BackfillProjectIdForPCiPipelinesConfig < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  restrict_gitlab_migration gitlab_schema: :gitlab_ci
  disable_ddl_transaction!

  BATCH_SIZE = 1_000

  def up
    annotations_model = define_batchable_model('p_ci_pipelines_config', primary_key: :id)

    annotations_model.each_batch(column: :pipeline_id) do |batch|
      batch
        .where('p_ci_pipelines_config.pipeline_id = p_ci_pipelines.id')
        .where('p_ci_pipelines_config.partition_id = p_ci_pipelines.partition_id')
        .update_all('project_id = p_ci_pipelines.project_id FROM p_ci_pipelines')
    end
  end

  def down
    # no-op
  end
end
