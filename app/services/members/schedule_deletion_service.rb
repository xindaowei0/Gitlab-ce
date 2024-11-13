# frozen_string_literal: true

module Members
  class ScheduleDeletionService
    include BaseServiceUtility

    def initialize(namespace, user, scheduled_by)
      @namespace = namespace
      @user = user
      @scheduled_by = scheduled_by
    end

    def execute
      return error('Invalid namespace') unless namespace.root?
      return error('User not authorized') unless can?(scheduled_by, :admin_group_member, namespace)

      schedule_deletion
    end

    private

    attr_reader :namespace, :user, :scheduled_by

    def schedule_deletion
      schedule = Members::DeletionSchedule.new(
        namespace: namespace,
        user: user,
        scheduled_by: scheduled_by
      )

      return error(schedule.errors.full_messages) unless schedule.save

      success(deletion_schedule: schedule)
    end
  end
end
