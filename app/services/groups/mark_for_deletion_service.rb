# frozen_string_literal: true

module Groups # rubocop:disable Gitlab/BoundedContexts -- existing top-level module
  class MarkForDeletionService < Groups::BaseService
    def execute
      ::Groups::DestroyService.new(group, current_user, params).execute
    end

    def async_execute
      ::Groups::DestroyService.new(group, current_user, params).async_execute
    end
  end
end

Groups::MarkForDeletionService.prepend_mod
