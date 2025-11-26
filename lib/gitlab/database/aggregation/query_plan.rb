# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      class QueryPlan
        include ActiveModel::Validations

        attr_reader :filters, :dimensions, :metrics, :order

        class << self
          def build(request, engine)
            plan = new

            filter_definitions = engine.filters.index_by(&:identifier)
            request.filters.each do |configuration|
              filter_definition = filter_definitions[configuration[:identifier]]

              if filter_definition.nil?
                add_error_for(plan, :filters, configuration[:identifier])
                break
              end

              plan.add_filter(filter_definition, configuration)
            end

            dimension_definitions = engine.dimensions.index_by(&:identifier)
            request.dimensions.each do |configuration|
              dimension_definition = dimension_definitions[configuration[:identifier]]
              if dimension_definition.nil?
                add_error_for(plan, :dimensions, configuration[:identifier])
                break
              end

              plan.add_dimension(dimension_definition, configuration)
            end

            metric_definitions = engine.metrics.index_by(&:identifier)
            request.metrics.each do |configuration|
              metric_definition = metric_definitions[configuration[:identifier]]
              if metric_definition.nil?
                add_error_for(plan, :metrics, configuration[:identifier])
                break
              end

              plan.add_metric(metric_definition, configuration)
            end

            request.order.each do |configuration|
              plan_part = plan.orderable_parts.detect do |plan_part|
                configuration.except(:direction) == plan_part.configuration
              end

              unless plan_part
                add_error_for(plan, :order, configuration[:identifier])
                break
              end

              plan.add_order(plan_part, configuration)
            end

            plan
          end

          def add_error_for(plan, object, identifier)
            plan.errors.add(object,
              format(s_("AggregationEngine|the specified identifier is not available: '%{identifier}'"),
                identifier: identifier))
          end
        end

        def initialize
          @filters = []
          @dimensions = []
          @metrics = []
          @order = []
        end

        def orderable_parts
          dimensions + metrics
        end

        def parts
          filters + dimensions + metrics + order
        end

        def add_dimension(definition, configuration)
          @dimensions << Dimension.new(definition, configuration)
        end

        def add_metric(definition, configuration)
          @metrics << Metric.new(definition, configuration)
        end

        def add_order(plan_part, configuration)
          @order << Order.new(plan_part, configuration)
        end

        def add_filter(definition, configuration)
          @filters << Filter.new(definition, configuration)
        end
      end
    end
  end
end
