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
          result
        end

        def reset
          super
          @operations = []
        end

        private

        def build_operation(ref)
          case ref.operation.to_sym
          when :upsert
            { "#{ref.partition_name}": { upsert: build_indexed_json(ref) }, ref: ref }
          when :delete
            { "#{ref.partition_name}": { delete: ref.identifier }, ref: ref }
          else
            raise StandardError, "Operation #{ref.operation} is not supported"
          end
        end

        def build_indexed_json(ref)
          json = ref.as_indexed_json.merge(partition_id: ref.partition_number)

          json.transform_values! do |value|
            if value.is_a?(Array)
              convert_to_pg_array(value)
            else
              value
            end
          end
        end

        def convert_to_pg_array(value)
          "[#{value.join(',')}]"
        end
      end
    end
  end
end
