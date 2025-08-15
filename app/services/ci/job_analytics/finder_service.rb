# frozen_string_literal: true

module Ci
  module JobAnalytics
    class FinderService
      attr_reader :project_id, :select_fields, :aggregations, :sort, :limit

      def initialize(project_id, select_fields, aggregations, sort, limit)
        @project_id = project_id
        @select_fields = select_fields
        @aggregations = aggregations
        @sort = sort
        @limit = limit
      end

      def execute
        build_finder.execute
      end

      def build_finder
        finder = ::ClickHouse::Finders::Ci::FinishedBuildsFinder.new
                  .for_project(project_id)
                  .select(*select_fields)
                  .select_aggregations(*aggregations)

        finder = finder.order_by(*Types::Ci::JobAnalyticsSortEnum.extract_sort_info(sort)) if sort
        finder = finder.limit(limit) if limit

        finder
      end
    end
  end
end
