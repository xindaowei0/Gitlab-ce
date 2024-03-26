# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class PopulateNextRunAtForCiPipelineSchedules < BatchedMigrationJob
      operation_name :update # This is used as the key on collecting metrics
      scope_to ->(relation) { relation.where(next_run_at: nil) }
      feature_category :continuous_integration

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |schedule|
            # There is a before_save hook that calculates and sets next_run_at
            ::Ci::PipelineSchedule.find(schedule.id).save!
          end
        end
      end
    end
  end
end
