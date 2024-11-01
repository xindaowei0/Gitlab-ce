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
      deletion_schedule = Members::DeletionSchedule.new(
        namespace: namespace,
        user: user,
        scheduled_by: scheduled_by
      )

      if deletion_schedule.save
        success(deletion_schedule: deletion_schedule)
      else
        error(deletion_schedule.errors.full_messages.join(', '))
      end
    end
  end
end
