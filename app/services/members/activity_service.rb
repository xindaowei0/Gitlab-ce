# frozen_string_literal: true

module Members
  class ActivityService
    include ExclusiveLeaseGuard

    def initialize(user, namespace)
      @user = user
      @namespace = namespace&.root_ancestor
    end

    def execute
      return ServiceResponse.error(message: 'Invalid params') unless namespace && user

      try_obtain_lease do
        if seat_assignment
          seat_assignment.update!(last_activity_on: Time.current)
        else
          GitlabSubscriptions::SeatAssignment.create!(namespace: namespace, user: user, last_activity_on: Time.current)
        end
      end

      ServiceResponse.success(message: 'Member activity tracked')
    end

    private

    attr_reader :user, :namespace, :members

    def lease_timeout
      5.minutes
    end

    def lease_key
      "members_activity_event:#{namespace.id}:#{user.id}"
    end

    def seat_assignment
      @seat_assignment ||= GitlabSubscriptions::SeatAssignment.by_namespace(namespace).by_user(user).first
    end
  end
end
