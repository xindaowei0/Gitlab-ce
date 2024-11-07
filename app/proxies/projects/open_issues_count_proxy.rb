# frozen_string_literal: true

module Projects
  class OpenIssuesCountProxy < BaseProxy
    def call(current_user = nil)
      return OpenIssuesCountService.new(project, current_user).count unless current_user.nil?

      BatchLoader.for(project).batch do |projects, loader|
        issues_count_per_project = BatchOpenIssuesCountService.new(projects).refresh_cache_and_retrieve_data

        issues_count_per_project.each do |project, count|
          loader.call(project, count)
        end
      end
    end
  end
end
