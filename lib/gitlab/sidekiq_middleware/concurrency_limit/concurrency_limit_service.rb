# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module ConcurrencyLimit
      class ConcurrencyLimitService
        # Class for managing queues for deferred workers

        def initialize(worker_name)
          @worker_name = worker_name
          @redis_key = "sidekiq:concurrency_limit:throttled_jobs:{#{worker_name.underscore}}"
        end

        class << self
          def add_to_queue!(worker_name, args, context)
            new(worker_name).add_to_queue!(args, context)
          end

          def has_jobs_in_queue?(worker_name)
            new(worker_name).has_jobs_in_queue?
          end

          def resume_processing!(worker_name, limit:)
            new(worker_name).resume_processing!(limit: limit)
          end

          def queue_size(worker_name)
            new(worker_name).queue_size
          end

          def counter_housekeeping(worker_name)
            new(worker_name).counter_housekeeping
          end

          def track_execution_start(worker_name)
            new(worker_name).track_execution_start
          end

          def track_execution_end(worker_name)
            new(worker_name).track_execution_end
          end

          def concurrent_worker_count(worker_name)
            new(worker_name).concurrent_worker_count
          end
        end

        def counter_housekeeping
          process_thread_ids = with_queue_meta_redis do |r|
            r.smembers(worker_executing_set_key)
          end

          return if process_thread_ids.empty?

          key_exists = with_queue_meta_redis do |r|
            keys = process_thread_ids.map { |pt| process_thread_worker_key(pt) }
            r.mget(*keys) # rubocop:disable CodeReuse/ActiveRecord -- not AR
          end

          to_remove = process_thread_ids.zip(key_exists).filter_map { |k, v| k if v != '1' }
          return if to_remove.empty?

          with_queue_meta_redis do |r|
            r.srem(worker_executing_set_key, to_remove)
          end
        end

        def track_execution_start
          with_queue_meta_redis do |r|
            r.pipelined do |p|
              p.sadd(worker_executing_set_key, process_thread_elem_names(sidekiq_pid, tid))
              p.set(process_thread_worker_key, 1, ex: 600)
            end
          end
        end

        def track_execution_end
          with_queue_meta_redis do |r|
            r.pipelined do |p|
              p.srem(worker_executing_set_key, process_thread_elem_names(sidekiq_pid, tid))
              p.unlink(process_thread_worker_key)
            end
          end
        end

        def concurrent_worker_count
          with_queue_meta_redis do |r|
            r.scard(worker_executing_set_key).to_i
          end
        end

        def add_to_queue!(args, context)
          with_redis do |redis|
            redis.rpush(redis_key, serialize(args, context))
          end

          deferred_job_counter.increment({ worker: worker_name })
        end

        def queue_size
          with_redis { |redis| redis.llen(redis_key) }
        end

        def has_jobs_in_queue?
          queue_size != 0
        end

        def resume_processing!(limit:)
          with_redis do |redis|
            jobs = next_batch_from_queue(redis, limit: limit)
            break if jobs.empty?

            jobs.each { |j| send_to_processing_queue(deserialize(j)) }

            remove_processed_jobs(redis, limit: jobs.length)

            jobs.length
          end
        end

        private

        attr_reader :worker_name, :redis_key

        def with_redis(&blk)
          Gitlab::Redis::SharedState.with(&blk) # rubocop:disable CodeReuse/ActiveRecord -- Not active record
        end

        def with_queue_meta_redis(&blk)
          Redis::QueuesMetadata.with(&blk) # rubocop:disable CodeReuse/ActiveRecord -- Not active record
        end

        def serialize(args, context)
          {
            args: args,
            context: context
          }.to_json
        end

        def deserialize(json)
          Gitlab::Json.parse(json)
        end

        def send_to_processing_queue(job)
          context = (job['context'] || {}).merge(related_class: self.class.name)

          Gitlab::ApplicationContext.with_raw_context(context) do
            args = job['args']

            Gitlab::SidekiqLogging::ConcurrencyLimitLogger.instance.resumed_log(worker_name, args)

            worker_name.safe_constantize&.perform_async(*args)
          end
        end

        def next_batch_from_queue(redis, limit:)
          return [] unless limit > 0

          redis.lrange(redis_key, 0, limit - 1)
        end

        def remove_processed_jobs(redis, limit:)
          redis.ltrim(redis_key, limit, -1)
        end

        def deferred_job_counter
          @deferred_job_count ||= ::Gitlab::Metrics.counter(:sidekiq_concurrency_limit_deferred_jobs_total,
            'Count of jobs deferred by the concurrency limit middleware.')
        end

        def sidekiq_pid
          Thread.current[:sidekiq_capsule].identity
        end

        def sidekiq_thread_id
          # https://github.com/sidekiq/sidekiq/blob/2451d70080db95cb5f69effcbd74381cf3b3f727/lib/sidekiq/logger.rb#L80
          (Thread.current.object_id ^ ::Process.pid).to_s(36)
        end

        def worker_executing_set_key
          "gitlab:{#{worker_class}}:executing"
        end

        def process_thread_worker_key(process_thread_id = nil)
          process_thread_id ||= process_thread_key(pid, tid)
          "gitlab:{#{worker_class}}:#{process_thread_id}"
        end

        def process_thread_elem_names(pid, tid)
          "#{pid}:#{tid}"
        end
      end
    end
  end
end
