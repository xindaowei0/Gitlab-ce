# frozen_string_literal: true

module Gitlab
  module ImportExport
    class StatisticsRestorer
      include ::Import::Framework::ProgressTracking

      attr_reader :project

      def initialize(project:, shared:)
        @project = project
        @shared = shared
      end

      def restore
        with_progress_tracking(scope: { project_id: project.id }, data: 'statistics_refresh') do
          @project.statistics.refresh!
        end
      rescue StandardError => e
        @shared.error(e)
        false
      end
    end
  end
end
