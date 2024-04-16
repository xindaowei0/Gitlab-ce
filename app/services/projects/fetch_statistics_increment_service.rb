# frozen_string_literal: true

module Projects
  class FetchStatisticsIncrementService
    include Gitlab::Utils::StrongMemoize

    attr_reader :project

    def initialize(project)
      @project = project
    end

    def execute
      increment_today_counter
    end

    private

    def table_name
      ProjectDailyStatistic.table_name
    end

    def increment_today_counter
      project_statistic_id(Date.today).increment_fetch_count!
    end

    def project_statistic_id(date)
      strong_memoize_with(:project_statistic_id, date) do
        ProjectDailyStatistic.find_or_create_project_daily_statistic(project.id, date)
      end
    end
  end
end
