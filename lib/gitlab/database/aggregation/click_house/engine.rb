# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module ClickHouse
        class Engine < Gitlab::Database::Aggregation::Engine
          extend ::Gitlab::Utils::Override

          INNER_QUERY_NAME = 'ch_aggregation_inner_query'

          # TODO: maybe split into `dimensions_mapping` and `metrics_mapping`?
          # Then we can add `method_missing` to Aggregation::Dimensions and Aggregation::Metrics classes
          def self.dimensions_mapping
            {
              column: Column
            }
          end

          def self.metrics_mapping
            {
              count: Count,
              mean: Mean,
              rate: Rate
            }
          end

          def self.filters_mapping
            {
              exact_match: ExactMatchFilter,
              range: RangeFilter
            }
          end

          # Example resulting query
          # SELECT
          #   `ch_aggregation_inner_query`.`dimension_0` AS dimension_0,
          #   COUNT(*) AS metric_0,
          #   countIf(`ch_aggregation_inner_query`.`metric_1_condition` = 1) AS metric_1,
          #   avgIf(`ch_aggregation_inner_query`.`metric_2`, `ch_aggregation_inner_query`.`metric_2_condition` = 1)
          #     AS metric_2
          # FROM (
          #   SELECT `agent_platform_sessions`.`flow_type` AS dimension_0,
          #     anyIfMerge(finished_event_at) IS NOT NULL AS metric_1_condition,
          #     anyIfMerge(finished_event_at)-anyIfMerge(created_event_at) AS metric_2,
          #     anyIfMerge(finished_event_at) IS NOT NULL AS metric_2_condition,
          #     `agent_platform_sessions`.`user_id`,
          #     `agent_platform_sessions`.`namespace_path`,
          #     `agent_platform_sessions`.`session_id`,
          #     `agent_platform_sessions`.`flow_type`
          #   FROM `agent_platform_sessions`
          #   GROUP BY ALL) ch_aggregation_inner_query
          # GROUP BY ALL
          def execute_query(plan)
            inner_projections, outer_projections = build_select_list_and_aliases(plan)

            query = context[:query_builder].select(*inner_projections)

            plan.filters.each { |filter| query = filter.definition.apply_inner(query, filter.configuration) }

            query = query.group(Arel.sql("ALL"))

            query = ::ClickHouse::Client::QueryBuilder.new(query, INNER_QUERY_NAME)
              .select(*outer_projections)

            # plan.filters.each { |filter| query = filter.definition.apply_outer(query, filter.configuration) }

            query = query.group(Arel.sql("ALL"))

            plan.order.each { |order| query = query.order(Arel.sql(order.instance_key), order.direction) }

            ::ClickHouse::Client.select(query, :main)
          end

          private

          def build_select_list_and_aliases(plan)
            inner_projections_list = []
            outer_projections_list = []

            plan.dimensions.each do |dimension|
              inner_projections, outer_projections = *build_dimension_selections(dimension)
              inner_projections_list += inner_projections
              outer_projections_list += outer_projections
            end

            plan.metrics.each do |metric|
              inner_projections, outer_projections = *build_metric_selections(metric)
              inner_projections_list += inner_projections
              outer_projections_list += outer_projections
            end

            # fill in primary_key
            inner_projections_list += (context[:primary_key_columns] || []).map { |n| context[:query_builder].table[n] }

            [inner_projections_list.compact, outer_projections_list]
          end

          def build_dimension_selections(dimension)
            alias_name = dimension.instance_key.to_s
            inner_context = context.merge(inner_query_name: INNER_QUERY_NAME)
            inner_projection = dimension.definition.to_inner_arel(inner_context)&.as(alias_name)

            outer_context = inner_context
            outer_context[:local_alias] = alias_name if inner_projection
            outer_projection = dimension.definition.to_outer_arel(outer_context).as(alias_name)

            [[inner_projection], [outer_projection]]
          end

          def build_metric_selections(metric)
            alias_name = metric.instance_key.to_s
            inner_context = context.merge(inner_query_name: INNER_QUERY_NAME)
            inner_projection = metric.definition.to_inner_arel(inner_context)&.as(alias_name)

            if metric.definition.if_expression
              condition_alias_name = "#{alias_name}_condition"
              condition_projection = metric.definition.condition_arel(inner_context)&.as(condition_alias_name)
            end

            outer_context = inner_context
            outer_context[:local_alias] = alias_name if inner_projection
            outer_context[:local_condition_alias] = condition_alias_name if condition_projection
            outer_projection = metric.definition.to_outer_arel(outer_context).as(alias_name)

            [[inner_projection, condition_projection], [outer_projection]]
          end
        end
      end
    end
  end
end
