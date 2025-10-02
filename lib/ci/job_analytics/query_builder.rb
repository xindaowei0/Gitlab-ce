# frozen_string_literal: true

module Ci
  module JobAnalytics
    class QueryBuilder
      attr_reader :project, :current_user, :select_fields, :aggregations,
        :sort, :source, :ref, :from_time, :to_time, :name_search

      # @param project [Project] The project to find jobs for
      # @param params [Hash] params for filtering and configuring the query builder
      # @option params [Array] :select_fields Fields to select
      # @option params [Array] :aggregations Aggregations to perform
      # @option params [String] :sort Sort order (ex. rate_of_success_asc)
      # @option params [String] :source Pipeline source
      # @option params [String] :ref Git reference
      # @option params [Time] :from_time Start time for filtering (defaults to 7 days ago)
      # @option params [Time] :to_time End time for filtering
      # @option params [String] :name_search Search by name of the pipeline jobs.
      def initialize(project:, current_user:, params: {})
        raise ArgumentError, 'project must be a valid Project instance' unless project.is_a?(Project)
        raise ArgumentError, 'current_user must be a valid User instance' unless current_user.is_a?(User)

        @project = project
        @current_user = current_user
        @select_fields = params[:select_fields] || []
        @aggregations = params[:aggregations] || []
        @sort = params[:sort]
        @source = params[:source]
        @ref = params[:ref]
        @from_time = params[:from_time] || 1.week.ago.utc
        @to_time = params[:to_time]
        @name_search = params[:name_search]
      end

      def execute
        return unless ::Gitlab::ClickHouse.enabled_for_analytics? && Ability.allowed?(current_user, :read_build,
          project)

        build_finder.query_builder
      end

      private

      def build_finder
        finder = ::ClickHouse::Finders::Ci::FinishedBuildsFinder.new
                                                                .for_project(project.id)
                                                                .select(*select_fields)
                                                                .select_aggregations(*aggregations)

        finder = finder.order_by(*extract_sort_info(sort)) if sort

        finder = finder.filter_by_job_name(name_search) if name_search

        finder.filter_by_pipeline_attrs(project: project,
          from_time: from_time,
          to_time: to_time,
          source: source,
          ref: ref
        )
      end

      def extract_sort_info(value)
        value.match(/(?<field>.*)_(?<dir>.*)/) => {field:, dir:}

        [field.to_sym, dir.to_sym]
      end
    end
  end
end
