# frozen_string_literal: true

# This concern contains shared functionality for bulk indexing documents in Elasticsearch and OpenSearch databases.

module ActiveContext
  module Databases
    module Concerns
      module ElasticIndexer
        include ActiveContext::Databases::Concerns::Indexer

        DEFAULT_MAX_BULK_SIZE = 10.megabytes

        attr_reader :index_operations, :delete_operations, :bulk_size

        def initialize(...)
          super
          @index_operations = []
          @delete_operations = []
          @bulk_size = 0
        end

        def add_ref(ref)
          @refs << ref
          build_operations(ref)

          bulk_size >= bulk_threshold
        end

        def empty?
          index_operations.empty? && delete_operations.empty?
        end

        def bulk
          results = []

          results << client.bulk(body: index_operations.flatten, refresh: true) unless index_operations.empty?

          delete_operations.each do |op|
            results << client.delete_by_query(
              index: op[:index],
              body: op[:body]
            )
          end

          results
        end

        def process_bulk_errors(results)
          failed_refs_set = Set.new

          results.each do |result|
            next unless result['errors']

            result['items'].each do |item|
              op = item['index'] || item['update'] || item['delete']

              next unless op.nil? || op['error']

              ref = refs.find { |ref| ref.identifier == extract_identifier(op['_id']) }

              logger.warn(
                'message' => 'indexing_failed',
                'meta.indexing.error' => op&.dig('error') || 'Operation was nil',
                'meta.indexing.status' => op&.dig('status'),
                'meta.indexing.operation_type' => item.each_key.first,
                'meta.indexing.ref' => ref&.serialize,
                'meta.indexing.identifier' => ref&.identifier
              )

              failed_refs_set.add(ref) if ref
            end
          end

          failed_refs_set.to_a
        end

        def reset
          super
          @index_operations = []
          @delete_operations = []
          @bulk_size = 0
        end

        private

        def build_operations(ref)
          case ref.operation.to_sym
          when :index, :upsert
            ref.jsons.map.with_index do |hash, index|
              add_operation(type: :index, op: [
                { update: { _index: ref.partition, _id: unique_identifier(ref, index), routing: ref.routing }.compact },
                { doc: hash, doc_as_upsert: true }
              ])
            end

            add_operation(type: :delete, op: { index: ref.partition, body: delete_query(ref: ref, ref_version: true) })
          when :delete
            add_operation(type: :delete, op: { index: ref.partition, body: delete_query(ref: ref) })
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

        def logger
          @logger ||= ActiveContext::Config.logger
        end

        def add_operation(type:, op:)
          case type
          when :index
            @index_operations << op
          when :delete
            @delete_operations << op
          end

          @bulk_size += calculate_operation_size(op)
        end

        def delete_query(ref:, ref_version: false)
          query = {
            query: {
              bool: {
                filter: [
                  {
                    term: {
                      ref_id: ref.identifier
                    }
                  }
                ]
              }
            }
          }

          if ref_version
            query[:query][:bool][:must_not] = [
              {
                term: {
                  ref_version: {
                    value: ref.ref_version
                  }
                }
              }
            ]
          end

          query
        end
      end
    end
  end
end
