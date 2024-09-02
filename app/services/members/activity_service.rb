# frozen_string_literal: true

module Members
  class ActivityService
    def initialize(user, namespace)
      @user = user
      @namespace = namespace&.root_ancestor
    end

    def execute
      return ServiceResponse.error(message: 'Invalid params') unless namespace && user

      seat_assignment = GitlabSubscriptions::SeatAssignments::FindOrCreateService.execute(namespace, user)

      seat_assignment.touch(:last_activity_on) if seat_assignment.last_activity_on < 24.hours.ago

      ServiceResponse.success(message: 'Member activity tracked')
    end

    private

    attr_reader :user, :namespace
  end
end
