# frozen_string_literal: true

module Resolvers
  module Analytics
    module Aggregation
      module EngineResolver
        class BaseEngineResolver < BaseResolver # rubocop:disable Graphql/ResolverType -- type declared in subclasses
          class << self
            attr_accessor :engine
          end

          include LooksAhead

          argument :order_by,
            [Types::Analytics::Aggregation::OrderType],
            required: false,
            description: 'Sorting order for the aggregated data.'

          def resolve_with_lookahead(**arguments)
            response = engine.execute(build_aggregation_request(arguments))

            raise GraphQL::ExecutionError, errors.full_messages.join(' ') unless response.success?

            response.payload[:data].to_a
          end

          private

          def engine
            engine_class.new(context: { scope: aggregation_scope })
          end

          def engine_class
            self.class.engine
          end

          def aggregation_scope
            raise NoMethodError # must be overloaded in dynamic class definition
          end

          def build_aggregation_request(arguments)
            selections = lookahead.selections&.first&.selections || []

            # prepare order
            order = arguments.delete(:order_by)&.map do |o|
              o.to_hash.tap do |ord|
                ord[:identifier] = ord[:identifier].to_sym
              end
            end

            # prepare filters: arguments - orderBy = filters
            filters = arguments.map { |key, values| { identifier: key.to_sym, values: values } }

            # prepare dimensions
            dimensions_selection = selections.detect { |s| s.name == :dimensions }
            dimensions = dimensions_selection ? build_parts_from_selection(dimensions_selection.selections) : []

            # prepare metrics
            metric_selections = selections.reject { |s| s.name == :dimensions }
            metrics = build_parts_from_selection(metric_selections)

            ::Gitlab::Database::Aggregation::Request.new(
              filters: filters, dimensions: dimensions, metrics: metrics, order: order
            )
          end

          def build_parts_from_selection(selections)
            selections.map do |field|
              { identifier: field.name.to_sym, parameters: field.arguments || {} }
            end
          end
        end

        class << self
          def build(engine, **graphql_context, &block)
            klass = Class.new(BaseEngineResolver)
            klass.engine = engine
            adapter = ::Gitlab::Database::Aggregation::Graphql::Adapter
            klass.class_eval do
              type Types::Analytics::Aggregation::EngineResponseType.build(engine, **graphql_context).connection_type,
                null: true

              adapter.each_filter_argument(engine.filters) do |name, type, kwargs|
                argument(name, type, **kwargs) # rubocop:disable Graphql/Descriptions -- defined in adapter
              end
            end
            klass.class_eval(&block) if block

            klass
          end
        end
      end
    end
  end
end
