# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module ClickHouse
        class Column < PartDefinition
          attr_reader :if_expression

          def initialize(*args, **kwargs)
            super
            @if_expression = kwargs[:if]
          end

          def identifier
            :"column_#{name}"
          end

          def condition_arel(_context)
            if_expression&.call
          end

          def to_inner_arel(context)
            expression ? expression.call : context[:query_builder].table[name]
          end

          def to_outer_arel(context)
            Arel::Table.new(context[:inner_query_name])[context.fetch(:local_alias, name)]
          end
        end
      end
    end
  end
end
