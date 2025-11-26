# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module ActiveRecord
        class TimestampColumn < Column
          attr_reader :granularities

          DEFAULT_GRANULARITY = :month

          def initialize(*args, granularities: [DEFAULT_GRANULARITY], **kwargs)
            super
            @granularities = granularities.to_set.freeze
          end

          def identifier
            :"timestamp_column_#{name}"
          end

          def to_hash
            super.merge(
              kind: :timestamp_column,
              granularities: granularities.to_a,
              default_granularity: DEFAULT_GRANULARITY
            )
          end

          def validate_part(part)
            return if granularities.include?(part.configuration[:granularity])

            part.errors.add(:granularity,
              format(s_("AggregationEngine|Unknown granularity \"%{granularity}\""),
                granularity: part.configuration[:granularity]))
          end

          def instance_key(context)
            "#{context[:identifier]}_#{context[:granularity]}"
          end

          def to_arel(context)
            granularity = context.dig(name, :granularity)

            quoted_string = context[:scope].model.connection.quote(granularity)

            expr = expression ? expression.call : context[:arel_table][name]
            Arel::Nodes::NamedFunction.new('date_trunc', [Arel.sql(quoted_string), expr])
          end
        end
      end
    end
  end
end
