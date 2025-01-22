# frozen_string_literal: true

module ActiveContext
  module Databases
    module Elasticsearch
      class Adapter
        include ActiveContext::Databases::Concerns::Adapter

        DEFAULT_MAX_BULK_SIZE = 10.megabytes

        attr_reader :bulk_size, :operations

        def initialize(options)
          super
          @bulk_size = 0
          @operations = []
        end

        def client_klass
          ActiveContext::Databases::Elasticsearch::Client
        end

        def add_ref(ref)
          operation = build_operation(ref)
          @refs << ref
          @operations << operation
          @bulk_size += calculate_operation_size(operation)

          bulk_size >= bulk_threshold
        end

        def empty?
          operations.empty?
        end

        def bulk
          client.client.bulk(body: operations.flatten)
        end

        def process_bulk_errors(result)
          return [] unless result['errors']

          failed_refs = []
          result['items'].each_with_index do |item, index|
            op = item['index'] || item['update'] || item['delete']
            failed_refs << refs[index] if op.nil? || op['error']
          end

          failed_refs
        end

        def reset
          super
          @operations = []
          @bulk_size = 0
        end

        private

        def build_operation(ref)
          case ref.operation.to_sym
          when :index, :upsert
            [
              { update: { _index: ref.index_name, _id: ref.identifier, routing: ref.routing }.compact },
              { doc: ref.as_indexed_json, doc_as_upsert: true }
            ]
          when :delete
            [{ delete: { _index: ref.index_name, _id: ref.identifier, routing: ref.routing }.compact }]
          else
            raise StandardError, "Operation #{ref.operation} is not supported"
          end
        end

        def calculate_operation_size(operation)
          operation.to_json.bytesize + 2 # Account for newlines
        end

        def bulk_threshold
          @bulk_threshold ||= options[:max_bulk_size_bytes] || DEFAULT_MAX_BULK_SIZE
        end
      end
    end
  end
end
