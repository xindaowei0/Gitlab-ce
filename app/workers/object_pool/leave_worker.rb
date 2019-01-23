# frozen_string_literal: true

module ObjectPool
    class LeaveWorker
      include ApplicationWorker
      include ObjectPoolQueue
      include ExclusiveLeaseGuard

      attr_reader :project
      attr_reader :pool

      def perform(project, pool_id)
        @project = project
        @pool = PoolRepository.find_by_id(pool_id)
        return unless pool

        try_obtain_lease do
          # put project in read only mode
            project.set_repository_read_only!
            pool.reduplicate(project.repository)
            pool.leave_pool_repository
            project.set_repository_writable!
        end
      end
   end
