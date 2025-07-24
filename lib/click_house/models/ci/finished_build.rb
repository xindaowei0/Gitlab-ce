# frozen_string_literal: true

module ClickHouse # rubocop:disable Gitlab/BoundedContexts -- Existing module
  module Models
    module Ci
      class FinishedBuild < ClickHouse::Models::BaseModel
        ALLOWED_TO_GROUP = %i[name].freeze
        ALLOWED_TO_SELECT = %i[name stage_id].freeze
        ALLOWED_TO_ORDER = %i[mean_duration_in_seconds p95_duration_in_seconds].freeze
        ALLOWED_AGGREGATIONS = %i[
          mean_duration_in_seconds
          p95_duration_in_seconds
          rate_of_success
          rate_of_failed
          rate_of_canceled
          rate_of_skipped
        ].freeze
        STATUS = %w[success failed canceled skipped].freeze

        # Error messages
        ERROR_MESSAGES = {
          select: "Cannot select by column '%{column}'",
          select_list: "Cannot select by one or more columns in column list '%{columns}'",
          group: "Cannot group by column '%{column}'",
          order: "Cannot order by column '%{column}'"
        }.freeze

        ALLOWED_COLUMNS_BY_OPERATION = {
          select: ALLOWED_TO_SELECT,
          group: ALLOWED_TO_GROUP,
          order: ALLOWED_TO_ORDER
        }.freeze

        # rubocop: disable CodeReuse/ActiveRecord -- this is a ClickHouse model
        class << self
          def table_name
            'ci_finished_builds'
          end

          def primary_key
            :id
          end

          def for_project(project_id)
            new.where(project_id: project_id)
          end
        end

        def select(column_name:, aggregate: false)
          validate_column!(column_name, :select, aggregate)

          query = super(column_name)
          aggregate ? query : query.group(column_name)
        end

        def select_list(column_names)
          invalid_columns = column_names - ALLOWED_TO_SELECT
          unless invalid_columns.empty?
            raise ArgumentError,
              format(ERROR_MESSAGES[:select_list], columns: invalid_columns)
          end

          column_names.reduce(self) { |query, column| query.select(column_name: column) }
        end

        # Aggregation methods
        def mean_duration_in_seconds
          select(
            column_name: build_duration_aggregate('avg', 'mean_duration_in_seconds'),
            aggregate: true
          )
        end

        def p95_duration_in_seconds
          select(
            column_name: build_duration_aggregate('quantile(0.95)', 'p95_duration_in_seconds'),
            aggregate: true
          )
        end

        def rate_of_status(status: 'success')
          # Prevent SQL injection by validating status
          validate_status!(status)

          select(
            column_name: build_rate_aggregate(status),
            aggregate: true
          )
        end

        def order_by(column_name:, direction: :asc)
          validate_column!(column_name, :order)

          order(Arel::Nodes::SqlLiteral.new(column_name.to_s), direction)
        end

        def group_by(column_name: :name)
          validate_column!(column_name, :group)

          group(column_name)
        end

        # Meta methods for STATUSes
        STATUS.each do |status|
          define_singleton_method(:"rate_of_#{status}") do
            rate_of_status(status: status)
          end
        end

        private

        # Helper methods
        def validate_column!(column_name, operation, aggregate = false)
          return if aggregate && operation == :select
          return if ALLOWED_COLUMNS_BY_OPERATION[operation].include?(column_name)

          raise ArgumentError, format(ERROR_MESSAGES[operation], column: column_name)
        end

        def validate_status!(status)
          return if STATUS.include?(status.to_s)

          raise ArgumentError, "Invalid status: #{status}. Must be one of: #{STATUS.join(', ')}"
        end

        def build_duration_aggregate(function, alias_name)
          duration_function = Arel::Nodes::NamedFunction.new(
            function,
            [@query_builder.table[:duration]]
          )

          Arel::Nodes::Division.new(
            duration_function,
            Arel::Nodes.build_quoted(1000.0)
          ).as(alias_name)
        end

        def build_rate_aggregate(status)
          count_if = Arel::Nodes::NamedFunction.new(
            'countIf',
            [
              Arel::Nodes::Equality.new(
                @query_builder.table[:status],
                Arel::Nodes.build_quoted(status)
              )
            ]
          )

          total_count = Arel::Nodes::NamedFunction.new('count', [])

          Arel::Nodes::Multiplication.new(
            Arel::Nodes::Division.new(count_if, total_count),
            Arel::Nodes.build_quoted(100)
          ).as("rate_of_#{status}")
        end

        # rubocop: enable CodeReuse/ActiveRecord
      end
    end
  end
end
