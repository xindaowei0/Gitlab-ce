# frozen_string_literal: true

module Types
  module Analytics
    module Aggregation
      module EngineResponseType
        class << self
          def build(engine, graphql_context)
            adapter = ::Gitlab::Database::Aggregation::Graphql::Adapter
            mounted_engine_name = adapter.mounted_engine_name(graphql_context[:name])

            Class.new(BaseObject) do
              include BaseResponseType
              graphql_name "#{mounted_engine_name}AggregationResponse"
              description "Response for #{mounted_engine_name} aggregation engine"

              field :dimensions,
                Types::Analytics::Aggregation::EngineResponseDimensionsType.build(engine, **graphql_context),
                resolver_method: :object,
                description: 'Aggregation dimensions. Every selected dimension will be used for aggregation.'

              engine.metrics.each { |metric| declare_parameterized_field(metric) }
            end
          end
        end
      end
    end
  end
end
