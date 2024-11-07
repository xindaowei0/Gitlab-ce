# frozen_string_literal: true

module Projects
  class OpenMergeRequestsCountProxy < BaseProxy
    def call
      BatchLoader.for(project).batch do |projects, loader|
        BatchOpenMergeRequestsCountService.new(projects)
          .refresh_cache_and_retrieve_data
          .each { |project, count| loader.call(project, count) }
      end
    end
  end
end
