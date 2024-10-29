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

    DEFAULT_SIDEKIQ_LIMITS = {
      main_db_duration_limit_per_worker: {
        resource_key: 'db_main_duration_s',
        metadata: {
          db_config_name: 'main'
        },
        scopes: [
          'worker_name'
        ],
        rules: [
          {
            selector: Gitlab::SidekiqConfig::WorkerMatcher.new("worker_name=#{HIGH_DB_DURATION_WORKERS.join(',')}"),
            limit: {
              threshold: 3000,
              interval: 60
            }
          },
          {
            selector: Gitlab::SidekiqConfig::WorkerMatcher.new("*"),
            limit: {
              threshold: 1000,
              interval: 60
            }
          }
        ]
      },
      ci_db_duration_limit_per_worker: {
        resource_key: 'db_main_duration_s',
        metadata: {
          db_config_name: 'ci'
        },
        scopes: [
          'worker_name'
        ],
        rules: [
          {
            selector: Gitlab::SidekiqConfig::WorkerMatcher.new("worker_name=#{HIGH_DB_DURATION_WORKERS.join(',')}"),
            limit: {
              threshold: 3000,
              interval: 60
            }
          },
          {
            selector: Gitlab::SidekiqConfig::WorkerMatcher.new("*"),
            limit: {
              threshold: 1000,
              interval: 60
            }
          }
        ]
      }
    }.freeze

    # name         - <String> name of the limit to be used in ApplicationRateLimiter
    # resource_key - <String> Key in SafeRequestStore which tracks a resource usage
    # scopes       - <String> Key in ApplicationContext or the worker_name
    # metadata     - <Hash> Hash containing metadata for various usage, e.g. emitting extra logs/metrics
    #                or further logic checks before throttling.
    # threshold    - <Integer> Maximum resource usage given an interval
    # interval     - <Integer> Seconds before a resource usage tracking is refreshed
    Limit = Struct.new(:name, :resource_key, :scopes, :metadata, :threshold, :interval)

    class << self
      def limits_for(worker_name)
        worker_class = worker_name.safe_constantize
        return [] if worker_class.nil?

        metadata = ::Gitlab::SidekiqConfig::Worker.new(worker_class, ee: false).to_yaml
        limits = []

        # NOTE: use hardcoded defaults in the initial phase.
        # Move to ApplicationSettings and eventually an external rate limiting service
        # through labkit.
        DEFAULT_SIDEKIQ_LIMITS.each do |name, l|
          config = match_rule(l[:rules], metadata)
          limits << Limit.new(
            name, l[:resource_key], l[:scopes], l[:metadata], config[:threshold], config[:interval]
          )
        end

        limits
      end

      private

      def match_rule(rules, metadata)
        rules.each do |rule|
          return rule[:limit] if rule[:selector].match?(metadata)
        end

        # If nothing found, return the last limit
        rules.last[:limit]
      end
    end
  end
end
