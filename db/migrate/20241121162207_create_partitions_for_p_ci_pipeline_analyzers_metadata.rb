# frozen_string_literal: true

class CreatePartitionsForPCiPipelineAnalyzersMetadata < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  enable_lock_retries!

  def up
    connection.execute(<<~SQL)
      LOCK TABLE p_ci_pipelines IN SHARE ROW EXCLUSIVE MODE;
      LOCK TABLE ONLY p_ci_pipeline_analyzers_metadata IN ACCESS EXCLUSIVE MODE;

      CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_pipeline_analyzers_metadata_100
        PARTITION OF p_ci_pipeline_analyzers_metadata
        FOR VALUES IN (100);

      CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_pipeline_analyzers_metadata_101
        PARTITION OF p_ci_pipeline_analyzers_metadata
        FOR VALUES IN (101);
    SQL
  end

  def down
    connection.execute(<<~SQL)
      DROP TABLE IF EXISTS gitlab_partitions_dynamic.ci_pipeline_analyzers_metadata_100;
      DROP TABLE IF EXISTS gitlab_partitions_dynamic.ci_pipeline_analyzers_metadata_101;
    SQL
  end
end
