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
              graphql_name "#{mounted_engine_name}AggregationResponseDimensions"
              description "Response dimensions for #{mounted_engine_name} aggregation engine"

              engine.dimensions.each do |dimension|
                params = dimension.respond_to?(:parameters) ? dimension.parameters : {}
                field dimension.identifier.to_sym,
                  adapter.graphql_type(dimension.type),
                  null: true,
                  description: dimension.description do
                  params.each do |param_name, param_config|
                    argument param_name, adapter.graphql_type(param_config[:type]),
                      required: false, description: param_config[:description]
                  end
                end

                define_method(dimension.identifier) do |**field_kwargs|
                  allowed_params = field_kwargs.slice(*params.keys)

                  object[dimension.instance_key(parameters: allowed_params)]
                end
              end

              # adapter.dimensions_to_fields(engine.dimensions) do |field_name, type, params, kwargs|
              #   field(field_name, type, **kwargs) do-- defined in adapter
              #     params.each do |param_name, param_config|
              #       argument(*adapter.parameter_to_argument(param_name, param_config))-- defined in adapter
              #     end
              #   end

              #   define_method(field_name) do |**field_kwargs|
              #     allowed_params = field_kwargs.slice(*params.pluck(:identifier))-- not AR

              #     part = engine.parts.detect { |d| d.identifier == field_name }
              #     key = part.instance_key(parameters: allowed_params)

              #     object[key]
              #   end
              # end
            end
          end
        end
      end
    end
  end
end
