# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module ActiveRecord
        class AggregationResult
          include Enumerable

          def initialize(engine, plan, relation)
            @engine = engine
            @plan = plan
            @relation = relation
          end

          # TODO: add interface for paginating

          delegate :to_a, :[], :each, to: :loaded_results

          private

          attr_reader :engine, :plan, :relation

          def loaded_results
            @loaded_results ||= begin
              # TODO: move limit to pagination connection
              raw_data = relation.model.connection.select_all(relation.limit(1000).to_sql)

              Formatter.new(engine, plan).format_data(raw_data)
            end
          end
        end
      end
    end
  end
end
