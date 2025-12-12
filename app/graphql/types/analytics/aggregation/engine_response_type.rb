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
              graphql_name "#{mounted_engine_name}AggregationResponse"
              description "Response for #{mounted_engine_name} aggregation engine"

              field :dimensions,
                Types::Analytics::Aggregation::EngineResponseDimensionsType.build(engine, **graphql_context),
                description: 'Aggregation dimensions. Every selected dimension will be used for aggregation.',
                resolver_method: :object

              engine.metrics.each do |metric|
                params = metric.respond_to?(:parameters) ? metric.parameters : {}
                field metric.identifier.to_sym,
                  adapter.graphql_type(metric.type),
                  null: true,
                  description: metric.description do
                  params.each do |param_name, param_config|
                    argument param_name, adapter.graphql_type(param_config[:type]),
                      required: false, description: param_config[:description]
                  end
                end

                define_method(metric.identifier) do |**field_kwargs|
                  allowed_params = field_kwargs.slice(*params.keys)

                  object[metric.instance_key(parameters: allowed_params)]
                end
              end
            end
          end
        end
      end
    end
  end
end
