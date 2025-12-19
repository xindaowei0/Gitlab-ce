# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module Graphql
        module Adapter
          class << self
            def mounted_engine_name(name)
              name.to_s.downcase.camelize(:lower)
            end

            def each_filter_argument(filters)
              filters.each do |filter|
                filter_to_arguments(filter).each { |args| yield(*args) }
              end
            end

            def graphql_type(type)
              case type.to_sym
              when :string then ::GraphQL::Types::String
              when :integer then ::GraphQL::Types::Int
              when :boolean then ::GraphQL::Types::Boolean
              when :float then ::GraphQL::Types::Float
              when :date then ::Types::DateType
              when :datetime then ::Types::TimeType
              end
            end

            private

            def filter_to_arguments(filter)
              case filter
              when ::Gitlab::Database::Aggregation::ClickHouse::ExactMatchFilter
                [[filter.identifier, [graphql_type(filter.type)], { required: false, description: filter.description }]]
              when ::Gitlab::Database::Aggregation::ClickHouse::RangeFilter
                [[:"#{filter.identifier}_from",
                  graphql_type(filter.type),
                  { required: false, description: "#{filter.description}. Start of the range." }],
                  [:"#{filter.identifier}_to",
                    graphql_type(filter.type),
                    { required: false, description: "#{filter.description}. End of the range." }]]
              end
            end
          end
        end
      end
    end
  end
end
