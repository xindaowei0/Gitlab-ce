# frozen_string_literal: true

module Members
  class ScheduledDestructionWorker
    include ApplicationWorker
    include LimitedCapacity::Worker
    include Gitlab::Utils::StrongMemoize

    data_consistency :sticky
    feature_category :seat_cost_management
    urgency :low
    idempotent!

    MAX_RUNNING_JOBS = 1

    def perform_work
      @execution_tracker = Gitlab::Utils::ExecutionTracker.new
      return unless member_deletion_schedule

      # log start/end times
      remove_user_from_namespace
    end

    def remaining_work_count(*_args)
      Members::DeletionSchedule.limit(max_running_jobs + 1).count
    end

    def max_running_jobs
      return 0 unless ::Feature.enabled?(:limited_capacity_member_destruction) # rubocop: disable Gitlab/FeatureFlagWithoutActor -- not required

      MAX_RUNNING_JOBS
    end

    private

    attr_reader :execution_tracker

    # rubocop: disable CodeReuse/ActiveRecord -- LimitedCapacity::Worker
    def find_next_deletion
      # if we add states (unstarted, running, completed, failed), then we need to
      # add a transaction block, lock and skip locked
      Members::DeletionSchedule.order(:created_at).first
    end

    def remove_user_from_namespace
      namespace = member_deletion_schedule.namespace
      user = member_deletion_schedule.user

      # remove members
      memberships = ::Member.in_hierarchy(namespace).where(user_id: user.id)
      memberships.find_each do |member|
        break if execution_tracker.over_limit?

        ::Members::DestroyService.new(current_user).execute(member, skip_subresources: true)
      end

      # when members removed, cleanup schedule:
      member_deletion_schedule.destroy! if memberships.count === 0
    end
    # rubocop: enable CodeReuse/ActiveRecord -- LimitedCapacity::Worker

    def member_deletion_schedule
      find_next_deletion
    end
    strong_memoize_attr :member_deletion_schedule
  end
end
