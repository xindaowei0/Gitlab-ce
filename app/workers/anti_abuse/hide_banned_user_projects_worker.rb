# frozen_string_literal: true

module AntiAbuse
  class HideBannedUserProjectsWorker
    include ApplicationWorker

    idempotent!
    feature_category :instance_resiliency
    data_consistency :delayed

    def perform(user_id)
      user = User.find_by_id(user_id)

      return unless user&.banned?
      return unless Feature.enabled?(:hide_banned_user_projects_worker, user, type: :wip)

      user.owned_projects.not_hidden.with_all_owners_banned.each_batch do |projects|
        hide_projects(projects)
      end
    end

    private

    def hide_projects(projects)
      projects.update_all(hidden: true)
    end
  end
end

::AntiAbuse::HideBannedUserProjectsWorker.prepend_mod
