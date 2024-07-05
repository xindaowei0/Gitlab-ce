# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillSbomOccurrencesVulnerabilitiesProjectId < BackfillDesiredShardingKeyJob
      operation_name :backfill_sbom_occurrences_vulnerabilities_project_id
      feature_category :dependency_management

      def perform
        each_sub_batch do |sub_batch|
          ::Gitlab::Database.allow_cross_joins_across_databases(
            url: 'https://gitlab.com/groups/gitlab-org/-/epics/14116#identified-cross-joins'
          ) do
            sub_batch.connection.execute(construct_query(sub_batch: sub_batch))
          end
        end
      end
    end
  end
end
