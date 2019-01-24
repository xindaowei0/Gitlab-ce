# frozen_string_literal: true

module ObjectPool
    class LeaveWorker
      include ApplicationWorker
      include ObjectPoolQueue
      include ExclusiveLeaseGuard

      sidekiq_options retry: 5, dead: false

      attr_reader :project
      attr_reader :pool
      class LeaveWorkerFailure < StandardError
        attr_accessor :error_messgae

        def initialize(error_message = nil)
          @error_message = error_message
        end

        def success?
          error_message.empty?
        end

        def to_s
          success? ? "LeaveWorker Success" : "LeaveWorker Failed: #{error_message}"
        end
      end

      def perform(project, pool_id)
        @project = project
        @pool = PoolRepository.find_by_id(pool_id)
        return unless pool

        # put project in read only mode
        raise LeaveWorkerFailure.new("reference count not 0") unless project.set_repository_read_only!
        pool.reduplicate(project.repository)
        pool.unlink_repository(project.repository)
        project.leave_pool_repository
        project.set_repository_writable!
      end
   end
end