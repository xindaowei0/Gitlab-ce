# frozen_string_literal: true

module Projects
  class MarkForDeletionService < BaseService
    def execute
      ::Projects::DestroyService.new(project, current_user, params).execute
    end

    def async_execute
      ::Projects::DestroyService.new(project, current_user, params).async_execute
    end
  end
end

Projects::MarkForDeletionService.prepend_mod
