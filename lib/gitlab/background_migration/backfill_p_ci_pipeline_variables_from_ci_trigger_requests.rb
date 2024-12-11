# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillPCiPipelineVariablesFromCiTriggerRequests < BatchedMigrationJob
      operation_name :backfill_p_ci_pipeline_variables_from_ci_trigger_requests
      feature_category :continuous_integration
      scope_to ->(relation) { relation.where.not(variables: nil) }

      UNIQUE_BY = %i[pipeline_id key partition_id].freeze

      def perform
        each_sub_batch do |sub_batch|
          items =
            to_ci_pipeline_variables(sub_batch)
              .uniq { |attr| attr.slice(*UNIQUE_BY) }
              .map { |attr| ci_pipeline_variable_model.new(attr) }

          ci_pipeline_variable_model.bulk_upsert!(items, unique_by: UNIQUE_BY)
        end
      end

      private

      def to_ci_pipeline_variables(sub_batch)
        sub_batch
          .joins('INNER JOIN p_ci_builds ON p_ci_builds.id = ci_trigger_requests.commit_id')
          .pluck(:'p_ci_builds.commit_id', :partition_id, :'p_ci_builds.project_id', :variables)
          .flat_map do |(pipeline_id, partition_id, project_id, variables)|
            variables_type
              .deserialize(variables)
              .map do |key, value|
                {
                  project_id: project_id,
                  pipeline_id: pipeline_id,
                  partition_id: partition_id,
                  key: key,
                  value: value
                }
              end
          end
      end

      def ci_pipeline_variable_model
        @ci_pipeline_variable_model ||=
          define_batchable_model(:p_ci_pipeline_variables, connection: connection, base_class: base_class)
          .tap do |klass|
            klass.include ::BulkInsertSafe
            klass.include ::Ci::HasVariable
            klass.include ::Ci::RawVariable

            klass.primary_key = :id
            klass.sequence_name = :ci_pipeline_variables_id_seq
          end
      end

      def variables_type
        @variables_type ||=
          define_batchable_model(:ci_trigger_requests, connection: connection, base_class: base_class)
          .tap do |klass|
            klass.serialize :variables
          end.type_for_attribute('variables')
      end

      def base_class
        @base_class ||= ::Gitlab::Database.application_record_for_connection(connection)
      end
    end
  end
end
