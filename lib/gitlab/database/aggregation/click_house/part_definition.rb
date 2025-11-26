# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module ClickHouse
        class PartDefinition < ::Gitlab::Database::Aggregation::PartDefinition
          def apply_inner(query_builder, filter_config)
            apply(query_builder, filter_config)
          end

          private

          def column(query_builder)
            expression&.call || query_builder.table[name]
          end

          def apply(_query_builder, _filter_config)
            raise NoMethodError
          end
        end
      end
    end
  end
end
