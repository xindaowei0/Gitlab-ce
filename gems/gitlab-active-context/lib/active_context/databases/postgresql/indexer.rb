# frozen_string_literal: true

module ActiveContext
  module Databases
    module Postgresql
      class Indexer
        include ActiveContext::Databases::Concerns::Indexer

        BATCH_SIZE = 1_000

        attr_reader :operations

        def initialize(...)
          super
          @operations = []
        end

        def add_ref(ref)
          @refs << ref
          @operations << build_operation(ref)

          refs.size >= BATCH_SIZE
        end

        def empty?
          refs.empty?
        end

        def bulk
          client.bulk_process(operations)
        end

        def process_bulk_errors(result)
          result.map { |operation| operation.values.last }
        end

        def reset
          super
          @operations = []
        end

        private

        def build_operation(ref)
          case ref.operation.to_sym
          when :index, :upsert
            { "#{ref.index_name}": { upsert: build_indexing_data(ref.as_indexed_json) }, ref: ref }
          when :delete
            { "#{ref.index_name}": { delete: ref.identifier }, ref: ref }
          else
            raise StandardError, "Operation #{ref.operation} is not supported"
          end
        end

        def build_indexing_data(data)
          data.transform_values do |value|
            case value
            when Date, Time, DateTime
              value.strftime('%Y-%m-%d %H:%M:%S')
            when Array
              "{#{value.join(',')}}"
            else
              value
            end
          end
        end
      end
    end
  end
end
