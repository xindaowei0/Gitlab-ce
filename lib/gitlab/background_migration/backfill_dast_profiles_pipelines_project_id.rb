# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillDastProfilesPipelinesProjectId < BackfillDesiredShardingKeyJob
      operation_name :backfill_dast_profiles_pipelines_project_id
      feature_category :dynamic_application_security_testing

      private

      def batching_method
        :distinct_each_batch
      end
    end
  end
end
