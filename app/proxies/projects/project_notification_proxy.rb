# frozen_string_literal: true

module Projects
  class ProjectNotificationProxy < BaseProxy
    def call(old_path_with_namespace)
      NotificationService.new.project_was_moved(project, old_path_with_namespace)
    end
  end
end
