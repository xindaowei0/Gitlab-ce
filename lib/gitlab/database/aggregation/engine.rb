# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      class Engine
        include ActiveModel::Validations

        TYPE_CASTERS = {
          integer: ->(v) { { integer_value: ::ActiveRecord::Type.lookup(:integer).cast(v) } },
          float: ->(v) { { float_value: ::ActiveRecord::Type.lookup(:float).cast(v) } },
          timestamp: ->(v) { { timestamp_value: ::ActiveRecord::Type.lookup(:datetime).cast(v) } },
          string: ->(v) { { string_value: v.to_s } }
        }.freeze

        class << self
          def name
            to_s
          end

          def metrics_mapping
            raise NoMethodError
          end

          def dimensions_mapping
            raise NoMethodError
          end

          def filters_mapping
            raise NoMethodError
          end

          def build(&block)
            Class.new(self).tap { |klass| klass.class_eval(&block) }
          end

          def dimensions(&block)
            return @dimensions || [] unless block

            @dimensions = DefinitionsCollector.new(dimensions_mapping).collect(&block)
          end

          def metrics(&block)
            return @metrics || [] unless block

            @metrics = DefinitionsCollector.new(metrics_mapping).collect(&block)
          end

          def filters(&block)
            return @filters || [] unless block

            @filters = DefinitionsCollector.new(filters_mapping).collect(&block)
          end

          def to_hash
            {
              metrics: metrics.map(&:to_hash),
              dimensions: dimensions.map(&:to_hash),
              filters: filters.map(&:to_hash)
            }
          end
        end

        attr_reader :context

        def initialize(context:)
          @context = context
        end

        def execute(request)
          plan = QueryPlan.build(request, self.class)
          run_validations(plan)
          errors.merge!(plan.errors)

          if errors.any?
            ServiceResponse.error(payload: { errors: errors }, message: errors.full_messages.join(', '))
          else
            ServiceResponse.success(payload: { data: execute_query(plan) })
          end
        end

        def execute_query(_plan)
          raise NoMethodError
        end

        private

        # Override this method if you want to add engine-specific validations.
        def run_validations(plan)
          ensure_instance_keys(:filters, plan.filters)
          ensure_instance_keys(:dimensions, plan.dimensions)
          ensure_instance_keys(:metrics, plan.metrics)

          ensure_valid_parts(:filters, plan.filters)
          ensure_valid_parts(:dimensions, plan.dimensions)
          ensure_valid_parts(:metrics, plan.metrics)
          ensure_valid_parts(:order, plan.order)

          return unless plan.metrics.empty?

          errors.add(:metrics, s_("AggregationEngine|at least one metric is required"))
        end

        def to_value_hash(type, value)
          TYPE_CASTERS.fetch(type).call(value)
        end

        def ensure_instance_keys(error_key, collection)
          instance_keys = collection.group_by(&:instance_key)
          duplicates = instance_keys.select { |_value, occurrences| occurrences.size > 1 }.values

          return unless duplicates.any?

          duplicate = duplicates.first.first

          placeholder = { identifier: duplicate.definition.identifier }
          errors.add(
            error_key,
            format(s_("AggregationEngine|duplicated identifier found: %{identifier}"), placeholder)
          )
        end

        def ensure_valid_parts(error_key, collection)
          collection.reject(&:valid?).each do |invalid_part|
            errors.add(error_key, invalid_part.errors.full_messages.join(''))
          end
        end
      end
    end
  end
end
