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
          table_name, partition = table_name_partition(ref)

          case ref.operation.to_sym
          when :upsert
            { "#{table_name}": { upsert: ref.as_indexed_json.merge(partition_id: partition) }, ref: ref }
          when :delete
            { "#{table_name}": { delete: ref.identifier }, ref: ref }
          else
            raise StandardError, "Operation #{ref.operation} is not supported"
          end
        end

        def table_name_partition(ref)
          [ref.partition_name.split('_')[..-2].join('_'), ref.partition_name.split('_').last]
        end
      end
    end
  end
end
