# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module ConcurrencyLimit
      class WorkersConcurrency
        class << self
          CACHE_EXPIRES_IN = 10.seconds
          LEASE_EXPIRES_IN = 5.seconds

          def current_for(worker:, skip_cache: false)
            worker_class = worker.is_a?(Class) ? worker : worker.class
            worker_name = worker_class.name

            workers(skip_cache: skip_cache)[worker_name].to_i
          end

          def workers(skip_cache: false)
            return workers_uncached if skip_cache

            with_cache do
              workers_uncached
            end
          end

          private

          def cache_key(suffix:)
            [name.underscore, suffix].join(':')
          end

          def with_cache
            Gitlab::Redis::SharedState.with do |redis|
              key_set = redis.set(cache_key(suffix: :lease), 1, ex: LEASE_EXPIRES_IN, nx: true)

              workers_cache_key = cache_key(suffix: :workers)

              break update_cache(redis, cache_key: workers_cache_key) { yield } if key_set

              tally = redis.get(workers_cache_key)
              break Gitlab::Json.parse(tally) if tally

              update_cache(redis, cache_key: workers_cache_key) { yield }
            end
          end

          def update_cache(redis, cache_key:)
            tally = yield
            redis.set(cache_key, tally.to_json, ex: CACHE_EXPIRES_IN)

            tally
          end

          def workers_uncached
            Gitlab::Redis::Queues.instances.values.flat_map do |instance| # rubocop:disable Cop/RedisQueueUsage -- iterating over instances is allowed as we pass the pool to Sidekiq
              Sidekiq::Client.via(instance.sidekiq_redis) do
                sidekiq_workers.map { |_process_id, _thread_id, work| ::Gitlab::Json.parse(work['payload'])['class'] }
              end
            end.tally
          end

          def sidekiq_workers
            Sidekiq::Workers.new.each
          end
        end
      end
    end
  end
end
