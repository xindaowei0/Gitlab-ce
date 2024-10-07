# frozen_string_literal: true

module Gitlab
  module SidekiqLimits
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

    Limit = Struct.new(:name, :key, :metadata, :value, :window)

    HIGH_DB_DURATION_WORKERS_LIMITS = HIGH_DB_DURATION_WORKERS.to_h do |w|
      limits = [
        Limit.new(:main_db_duration_limit, :db_main_duration_s, { db_config_name: :main }, 3_000, 60),
        Limit.new(:ci_db_duration_limit, :db_ci_duration_s, { db_config_name: :ci }, 3_000, 60)
      ]

      [w, limits]
    end

    CUSTOM_LIMITS = HIGH_DB_DURATION_WORKERS_LIMITS

    DEFAULT_LIMITS = [
      Limit.new(:main_db_duration_limit, :db_main_duration_s, { db_config_name: :main }, 1_000, 60),
      Limit.new(:ci_db_duration_limit, :db_ci_duration_s, { db_config_name: :ci }, 1_000, 60)
    ].freeze

    class << self
      def limits_for(worker_name)
        limits = CUSTOM_LIMITS[worker_name]
        return limits if limits

        DEFAULT_LIMITS
      end
    end
  end
end
