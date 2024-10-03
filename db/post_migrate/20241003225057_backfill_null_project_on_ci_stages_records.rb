# frozen_string_literal: true

class BackfillNullProjectOnCiStagesRecords < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  restrict_gitlab_migration gitlab_schema: :gitlab_ci
  disable_ddl_transaction!

  BATCH_SIZE = 500

  def up
    stages_model = define_batchable_model('p_ci_stages')

    stages_model.where(project_id: nil).each_batch(column: :id) do |batch|
      batch
        .where('p_ci_stages.pipeline_id = ci_pipelines.id')
        .update_all('project_id = ci_pipelines.project_id FROM ci_pipelines')
    end

    stages_model.where(project_id: nil).delete_all
  end

  def down
    # no-op
    # Not reversable
  end
end
