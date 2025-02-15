# frozen_string_literal: true

module AntiAbuse
  class BannedUserProjectDeletionWorker
    include ApplicationWorker
    include CronjobChildWorker

    idempotent!
    feature_category :instance_resiliency
    data_consistency :sticky
    deduplicate :until_executed, including_scheduled: true

    def perform(project_id)
      project = Project.find_by_id(project_id)

      return unless candidate_for_deletion?(project)

      Projects::DestroyService.new(project, Users::Internal.admin_bot).async_execute
    end

    private

    def candidate_for_deletion?(project)
      return false if Feature.disabled?(:delete_banned_user_projects, :instance, type: :gitlab_com_derisk)
      return false unless project
      return false if project.pending_delete

      # Make sure project is still created and owned by a banned user
      Project.by_ids(project.id).with_created_and_owned_by_banned_user.present?
    end
  end
end

::AntiAbuse::BannedUserProjectDeletionWorker.prepend_mod
