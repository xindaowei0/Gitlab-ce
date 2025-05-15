# frozen_string_literal: true

module Users
  class UserProjectsCounter
    attr_reader :user_ids

    def initialize(user_ids)
      @user_ids = user_ids
    end

    def execute
      ProjectAuthorization.for_user(user_ids).count_by_user_id
    end
  end
end
