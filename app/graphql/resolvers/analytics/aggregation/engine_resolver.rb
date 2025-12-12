# frozen_string_literal: true

module Resolvers
  module Analytics
    module Aggregation
      class EngineResolver < BaseResolver # rubocop:disable Graphql/ResolverType -- type declared in subclasses
        class << self
          attr_accessor :engine

          def build(engine, **graphql_context, &block)
            klass = Class.new(self)
            klass.engine = engine
            klass.class_eval do
              type Types::Analytics::Aggregation::EngineResponseType.build(engine, **graphql_context), null: true

              declare_filters
            end
            klass.class_eval(&block) if block

            klass
          end

          private

          def declare_filters
            adapter = ::Gitlab::Database::Aggregation::Graphql::Adapter
            adapter.each_filter_argument(engine.filters) do |name, type, kwargs|
              argument(name, type, **kwargs) # rubocop:disable Graphql/Descriptions -- defined in adapter
            end
          end
        end

        include LooksAhead

        argument :order_by,
          [Types::Analytics::Aggregation::OrderType],
          required: false,
          description: 'Sorting order for the aggregated data.'

        def resolve_with_lookahead(**arguments)
          request = build_aggregation_request(arguments)
          response = engine_class.new(context: { scope: aggregation_scope }).execute(request)

          if response.success?
            response.payload[:data].to_a # TODO: remove `.to_a` when pagination connection is implemented
          else
            # TODO: handle errors
            {
              errors: errors.map { |field, messages| { field: field, messages: messages } }
            }
          end
        end

        private

        def engine_class
          self.class.engine
        end

        def aggregation_scope
          raise NoMethodError # must be overloaded in dynamic class definition
        end

        def build_aggregation_request(arguments)
          selections = lookahead.selections.first.selections
          dimensions_selection = selections.detect { |s| s.name == :dimensions }
          dimensions = if dimensions_selection
                         dimensions_selection.selections.map do |s|
                           { identifier: s.name.to_sym, parameters: s.arguments }
                         end
                       else
                         []
                       end
          # prepare order
          order = arguments.delete(:order_by).map do |o|
            o.to_hash.tap do |ord|
              ord[:identifier] = ord[:identifier].to_sym
              ord[:parameters] ||= {}
            end
          end
          # prepare filters: arguments - orderBy = filters
          filters = arguments.map { |key, values| { identifier: key.to_sym, values: values } }

          # selections - dimensions = metrics
          metric_selections = selections.reject { |s| s.name == :dimensions }
          metrics = metric_selections.map do |selection|
            { identifier: selection.name.to_sym, parameters: selection.arguments }
          end

          ::Gitlab::Database::Aggregation::Request.new(
            filters: filters, dimensions: dimensions, metrics: metrics, order: order
          )
        end
      end
    end
  end
end
