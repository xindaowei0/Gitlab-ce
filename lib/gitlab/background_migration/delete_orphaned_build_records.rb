# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class DeleteOrphanedBuildRecords < BatchedMigrationJob
      operation_name :delete_orphaned_build_records # This is used as the key on collecting metrics
      feature_category :continuous_integration

      # scope_to ->(relation) { relation.where(created_at: "value") }

      def perform
        each_sub_batch do |sub_batch|
          all_build_commit_ids    = sub_batch.pluck(:commit_id)
          present_pipeline_ids    = CiPipeline.id_in(all_build_commit_ids).pluck(:id)
          orphan_build_commit_ids = all_build_commit_ids - present_pipeline_ids

          sub_batch.where(commit_id: orphan_build_commit_ids).delete_all
        end
      end

      class CiBuild < ::Ci::ApplicationRecord
        self.table_name = :p_ci_builds
        self.primary_key = :id
      end

      class CiPipeline < ::Ci::ApplicationRecord
        self.table_name = :p_ci_pipelines
        self.primary_key = :id

        def self.id_in(ids)
          where(id: ids)
        end
      end
    end
  end
end
