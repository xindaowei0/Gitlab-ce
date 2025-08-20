# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillJobEnvironments < BatchedMigrationJob
      operation_name :backfill_job_environments
      feature_category :deployment_management

      def perform
        each_sub_batch do |sub_batch|
          relation = sub_batch
            .where.not(expanded_environment_name: nil)
            .joins("INNER JOIN p_ci_builds ON p_ci_builds.partition_id = p_ci_builds_metadata.partition_id
                AND p_ci_builds.id = p_ci_builds_metadata.build_id")
            .select("p_ci_builds_metadata.project_id,
              p_ci_builds_metadata.build_id AS ci_job_id,
              p_ci_builds_metadata.expanded_environment_name,
              p_ci_builds_metadata.config_options -> 'environment' AS options,
              p_ci_builds.commit_id AS ci_pipeline_id")

          job_environment_attributes = relation.map { |metadata| extract_attributes(metadata) }
          values_list = Arel::Nodes::ValuesList.new(job_environment_attributes.map(&:values)).to_sql

          ApplicationRecord.connection.execute(<<~SQL)
            WITH ci_job_attributes(project_id, ci_job_id, ci_pipeline_id, expanded_environment_name, options) AS (#{values_list})
            INSERT INTO job_environments(project_id, environment_id, ci_job_id, ci_pipeline_id, deployment_id, expanded_environment_name, options)
            SELECT ci_job_attributes.project_id, environments.id, ci_job_id, ci_pipeline_id, deployments.id, expanded_environment_name, options::jsonb
            FROM ci_job_attributes
            INNER JOIN environments ON environments.project_id = ci_job_attributes.project_id
              AND environments.name = ci_job_attributes.expanded_environment_name
            LEFT JOIN deployments ON deployments.deployable_id = ci_job_attributes.ci_job_id
              AND deployments.deployable_type = 'CommitStatus'
            ON CONFLICT DO NOTHING
          SQL
        end
      end

      private

      def extract_attributes(metadata)
        attributes = metadata.attributes.slice('project_id', 'ci_job_id', 'ci_pipeline_id',
          'expanded_environment_name', 'options')

        options = attributes['options'] || {}
        kubernetes_options = options['kubernetes']&.slice('namespace')

        options = options.slice('action', 'deployment_tier')
        options['kubernetes'] = kubernetes_options if kubernetes_options.present?

        attributes['options'] = options.to_json
        attributes
      end
    end
  end
end
