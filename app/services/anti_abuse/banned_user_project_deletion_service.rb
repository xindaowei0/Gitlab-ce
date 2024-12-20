# frozen_string_literal: true

module AntiAbuse
  class BannedUserProjectDeletionService < BaseService
    def execute(project_id)
      project = Project.find_by_id(project_id)
      return ServiceResponse.success unless project

      Projects::DestroyService.new(project, ::Users::Internal.admin_bot).async_execute
    end
  end
end
