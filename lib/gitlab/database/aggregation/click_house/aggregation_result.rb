# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module ClickHouse
        class AggregationResult < Gitlab::Database::Aggregation::AggregationResult
          def limit(limit_value)
            self.class.new(
              engine,
              plan,
              query.limit(limit_value)
            )
          end

          def offset(offset_value)
            self.class.new(
              engine,
              plan,
              query.offset(offset_value)
            )
          end

          private

          def load_data
            Rails.logger.info query.to_sql
            ::ClickHouse::Client.select(query, :main)
          end
        end
      end
    end
  end
end
