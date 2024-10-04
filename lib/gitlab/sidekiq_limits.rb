# frozen_string_literal: true

module Gitlab
  module SidekiqLimits
    TRACKING_WINDOW_SECONDS = 60

    HIGH_DB_DURATION_WORKERS = %w[
      PipelineProcessWorker
      Ci::BuildFinishedWorker
      Ci::ArchiveTraceWorker
      Ci::InitialPipelineProcessWorker
      Ci::BuildTraceChunkFlushWorker
      PostReceive
      Ci::CreateDownstreamPipelineWorker
      Ci::UnlockPipelinesInQueueWorker
      ProcessCommitWorker
      UpdateMergeRequestsWorker
      WebHooks::LogExecutionWorker
    ].freeze

    HIGH_DB_DURATION_WORKERS_LIMITS = HIGH_DB_DURATION_WORKERS.to_h do |w|
      limits = {
        db_main_duration_s: {
          limit: 3_000,
          window: 60
        },
        db_ci_duration_s: {
          limit: 3_000,
          window: 60
        }
      }

      [w, limits]
    end

    CUSTOM_LIMITS = HIGH_DB_DURATION_WORKERS_LIMITS

    DEFAULT_LIMITS = {
      db_main_duration_s: {
        limit: 1_000,
        window: 60
      },
      db_ci_duration_s: {
        limit: 1_000,
        window: 60
      }
    }.freeze

    class << self
      def limits_for(worker_name)
        limits = CUSTOM_LIMITS[worker_name]
        return limits if limits

        DEFAULT_LIMITS
      end
    end
  end
end
