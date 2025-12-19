# frozen_string_literal: true

module Types
  module Analytics
    module Aggregation
      module EngineResponseDimensionsType
        class << self
          def build(engine, graphql_context)
            adapter = ::Gitlab::Database::Aggregation::Graphql::Adapter
            mounted_engine_name = adapter.mounted_engine_name(graphql_context[:name])

            Class.new(BaseObject) do
              include BaseResponseType
              graphql_name "#{mounted_engine_name}AggregationResponseDimensions"
              description "Response dimensions for #{mounted_engine_name} aggregation engine"

              engine.dimensions.each { |dimension| declare_parameterized_field(dimension) }
            end
          end
        end
      end
    end
  end
end
