# frozen_string_literal: true

module Ci
  module StuckPipelines
    class FixStuckPipelinesService
      include Gitlab::Utils::StrongMemoize

      # How long a pipeline can be in an active state with all jobs stopped
      STUCK_PIPELINE_TIMEOUT = 1.hour
      BATCH_SIZE = 100

      def execute
        Gitlab::AppLogger.info "#{self.class}: Starting stuck pipeline detection and fix"

        stuck_pipelines_count = 0

        loop do
          pipelines = find_stuck_pipelines.limit(BATCH_SIZE).to_a
          break if pipelines.empty?

          pipelines.each do |pipeline|
            if fix_stuck_pipeline(pipeline)
              stuck_pipelines_count += 1
            end
          end
        end

        Gitlab::AppLogger.info "#{self.class}: Fixed #{stuck_pipelines_count} stuck pipelines"

        { stuck_pipelines_fixed: stuck_pipelines_count }
      end

      private

      def find_stuck_pipelines
        # Find pipelines that:
        # 1. Are in an active state (running, pending, etc.)
        # 2. Have been updated more than STUCK_PIPELINE_TIMEOUT ago
        # 3. Have all jobs in stopped states (success, failed, canceled, skipped)
        # 4. Have at least one unprocessed job (indicating pipeline needs processing)
        Ci::Pipeline
          .joins(:statuses)
          .where(status: Ci::HasStatus::ACTIVE_STATUSES)
          .where(Ci::Pipeline.arel_table[:updated_at].lt(STUCK_PIPELINE_TIMEOUT.ago))
          .group(Ci::Pipeline.arel_table[:id])
          .having(
            'COUNT(CASE WHEN commit_statuses.status NOT IN (?) THEN 1 END) = 0',
            Ci::HasStatus::STOPPED_STATUSES
          )
          .having(
            'COUNT(CASE WHEN commit_statuses.processed = ? THEN 1 END) > 0',
            false
          )
      end

      def fix_stuck_pipeline(pipeline)
        return false unless pipeline_actually_stuck?(pipeline)

        Gitlab::ApplicationContext.with_context(project: pipeline.project) do
          log_fixing_message(pipeline)

          # Use the atomic processing service directly to ensure consistency
          success = Ci::PipelineProcessing::AtomicProcessingService.new(pipeline).execute

          if success
            # If pipeline still needs processing after the service call,
            # enqueue the worker again with a delay to avoid race conditions
            if pipeline.reload.needs_processing?
              PipelineProcessWorker.perform_in(30.seconds, pipeline.id)
            end

            log_fix_result(pipeline, success: true)
            return true
          else
            log_fix_result(pipeline, success: false)
            return false
          end
        end
      rescue StandardError => ex
        track_exception_for_pipeline(ex, pipeline)
        false
      end

      def pipeline_actually_stuck?(pipeline)
        # Double-check that the pipeline is actually stuck by verifying:
        # 1. It needs processing
        # 2. All its jobs are in stopped states
        return false unless pipeline.needs_processing?

        jobs_stopped = pipeline.statuses
          .latest
          .pluck(:status)
          .all? { |status| Ci::HasStatus::STOPPED_STATUSES.include?(status) }

        jobs_stopped
      end

      def log_fixing_message(pipeline)
        Gitlab::AppLogger.info(
          class: self.class.name,
          message: "Attempting to fix stuck pipeline",
          pipeline_id: pipeline.id,
          pipeline_status: pipeline.status,
          project_id: pipeline.project_id,
          pipeline_updated_at: pipeline.updated_at,
          needs_processing: pipeline.needs_processing?
        )
      end

      def log_fix_result(pipeline, success:)
        Gitlab::AppLogger.info(
          class: self.class.name,
          message: success ? "Successfully fixed stuck pipeline" : "Failed to fix stuck pipeline",
          pipeline_id: pipeline.id,
          pipeline_status: pipeline.reload.status,
          project_id: pipeline.project_id,
          success: success,
          still_needs_processing: pipeline.needs_processing?
        )
      end

      def track_exception_for_pipeline(ex, pipeline)
        Gitlab::ErrorTracking.track_exception(
          ex,
          pipeline_id: pipeline.id,
          pipeline_status: pipeline.status,
          project_id: pipeline.project_id
        )
      end
    end
  end
end
