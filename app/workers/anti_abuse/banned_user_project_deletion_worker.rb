# frozen_string_literal: true

module AntiAbuse
  class BannedUserProjectDeletionWorker
    include ApplicationWorker

    idempotent!
    feature_category :instance_resiliency
    data_consistency :sticky

    def perform(project_id)
      project = Project.find_by_id(project_id)

      return unless project
      return if project.pending_delete

      Projects::DestroyService.new(project, Users::Internal.admin_bot).async_execute
    end
  end
end
