module Gitlab
  module SidekiqMiddleware
    module ConcurrencyLimit
      class ConcurrencyLimitService
        def initialize(worker_name)
          @worker_name = worker_name
          @queue_manager = self.class.module_parent.const_get(:QueueManager).new(worker_name)
          @worker_execution_tracker = self.class.module_parent.const_get(:WorkerExecutionTracker).new(worker_name)
        end

        class << self
          # Queue Management

          def add_to_queue!(worker_name, args, context)
            new(worker_name).add_to_queue!(args, context)
          end

          def has_jobs_in_queue?(worker_name)
            new(worker_name).has_jobs_in_queue?
          end

          def queue_size(worker_name)
            new(worker_name).queue_size
          end

          def resume_processing!(worker_name, limit:)
            new(worker_name).resume_processing!(limit: limit)
          end

          # Worker Execution Tracking

          def track_execution_start(worker_name)
            new(worker_name).track_execution_start
          end

          def track_execution_end(worker_name)
            new(worker_name).track_execution_end
          end

          def cleanup_stale_trackers(worker_name)
            new(worker_name).cleanup_stale_trackers
          end

          def concurrent_worker_count(worker_name)
            new(worker_name).concurrent_worker_count
          end
        end

        # Queue Management

        def add_to_queue!(args, context)
          @queue_manager.add_to_queue!(args, context)
        end

        def has_jobs_in_queue?
          @queue_manager.has_jobs_in_queue?
        end

        def queue_size
          @queue_manager.queue_size
        end

        def resume_processing!(limit:)
          @queue_manager.resume_processing!(limit: limit)
        end

        # Worker Execution Tracking

        def track_execution_start
          @worker_execution_tracker.track_execution_start
        end

        def track_execution_end
          @worker_execution_tracker.track_execution_end
        end

        def cleanup_stale_trackers
          @worker_execution_tracker.cleanup_stale_trackers
        end

        def concurrent_worker_count
          @worker_execution_tracker.concurrent_worker_count
        end

        private

        attr_reader :worker_name, :queue_manager, :worker_execution_tracker
      end
    end
  end
end
