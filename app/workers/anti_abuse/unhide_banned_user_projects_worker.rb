# frozen_string_literal: true

module AntiAbuse
  class UnhideBannedUserProjectsWorker
    include ApplicationWorker

    idempotent!
    feature_category :instance_resiliency
    data_consistency :sticky

    def perform(user_id)
      user = User.find_by_id(user_id)

      return unless user
      return if user.banned?

      user.owned_projects.hidden.each_batch do |projects|
        projects.update_all(hidden: false)
      end
    end
  end
end
