# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module Graphql
        module Mounter
          def mount_aggregation_engine(engine, **options, &block)
            field Adapter.mounted_engine_name(options[:name]),
              description: options[:description],
              null: true,
              resolver_method: :object,
              resolver: Resolvers::Analytics::Aggregation::EngineResolver.build(engine, **options, &block)
          end
        end
      end
    end
  end
end
