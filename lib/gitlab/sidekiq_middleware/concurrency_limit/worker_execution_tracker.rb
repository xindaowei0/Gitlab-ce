module Gitlab
  module SidekiqMiddleware
    module ConcurrencyLimit
      class WorkerExecutionTracker
        TRACKING_KEY_TTL = 600

        def initialize(worker_name)
          @worker_name = worker_name
        end

        def track_execution_start
          process_thread_id = process_thread_elem_names(sidekiq_pid, sidekiq_tid)
          with_queue_meta_redis do |r|
            r.pipelined do |p|
              p.hset(worker_executing_hash_key, process_thread_id, 1)
              p.set(process_thread_worker_key(process_thread_id), 1, ex: TRACKING_KEY_TTL)
            end
          end
        end

        def track_execution_end
          process_thread_id = process_thread_elem_names(sidekiq_pid, sidekiq_tid)
          with_queue_meta_redis do |r|
            r.pipelined do |p|
              p.hdel(worker_executing_hash_key, process_thread_id)
              p.unlink(process_thread_worker_key(process_thread_id))
            end
          end
        end

        def cleanup_stale_trackers
          process_thread_ids = with_queue_meta_redis { |r| r.hkeys(worker_executing_hash_key) }
          return if process_thread_ids.empty?

          key_exists = with_queue_meta_redis do |r|
            keys = process_thread_ids.map { |pt| process_thread_worker_key(pt) }
            r.mget(*keys)
          end

          to_remove = process_thread_ids.zip(key_exists).filter_map { |k, v| k if v != '1' }
          return if to_remove.empty?

          dangling = to_remove.filter { |ptid| !still_executing?(ptid) }

          with_queue_meta_redis do |r|
            r.hdel(worker_executing_hash_key, dangling)
          end
        end

        def concurrent_worker_count
          with_queue_meta_redis { |r| r.hlen(worker_executing_hash_key).to_i }
        end

        private

        attr_reader :worker_name

        def with_queue_meta_redis(&blk)
          Redis::QueuesMetadata.with(&blk)
        end

        def worker_executing_hash_key
          "gitlab:{#{worker_name}}:executing"
        end

        def process_thread_worker_key(process_thread_id = nil)
          process_thread_id ||= process_thread_elem_names(sidekiq_pid, sidekiq_tid)
          "gitlab:{#{worker_name}}:#{process_thread_id}"
        end

        def process_thread_elem_names(pid, tid)
          "#{pid}:tid:#{tid}"
        end

        def sidekiq_pid
          Thread.current[:sidekiq_capsule].identity
        end

        def sidekiq_tid
          (Thread.current.object_id ^ ::Process.pid).to_s(36)
        end

        def still_executing?(ptid)
          pid, tid = ptid.split(":tid:")
          return unless pid && tid

          job_hash = fetch_sidekiq_process_work_hash(pid, tid)
          return if job_hash.empty?

          job_hash['class'] == worker_name && job_hash['created_at'].to_f < Time.now.to_f - TRACKING_KEY_TTL
        end

        def fetch_sidekiq_process_work_hash(pid, tid)
          job_hash = {}
          Gitlab::Redis::Queues.instances.values.flat_map do |instance|
            Sidekiq::Client.via(instance.sidekiq_redis) do
              hash = Sidekiq.redis { |r| r.hget("#{pid}:work", tid) }
              next if hash.nil?

              job_hash = ::Gitlab::Json.parse(Sidekiq.load_json(hash)['payload'])
              break if job_hash && !job_hash.empty?
            end
          end

          job_hash
        end
      end
    end
  end
end
