# frozen_string_literal: true

module ActiveContext
  module Databases
    module Elasticsearch
      # Transforms ActiveContext::Query objects into Elasticsearch query DSL format.
      #
      # This processor handles the conversion of various query types into their corresponding
      # Elasticsearch query structures, including:
      # - Term queries for exact matches (filter)
      # - Prefix queries for starts-with matches
      # - Bool queries for AND/OR combinations
      # - KNN queries for vector similarity search
      #
      # @example Basic filter query
      #   query = ActiveContext::Query.filter(status: 'active')
      #   processor = Processor.new
      #   processor.process(query)
      #   # => { query: { bool: { must: [{ term: { status: 'active' } }] } } }
      #
      # @example KNN with filter
      #   query = ActiveContext::Query
      #     .filter(status: 'active')
      #     .knn(target: 'embedding', vector: [0.1, 0.2], limit: 5)
      #   processor = Processor.new
      #   processor.process(query)
      #   # Returns combined bool and knn query
      class Processor
        include ActiveContext::Databases::Concerns::Processor

        # Transforms a query node into Elasticsearch query DSL
        #
        # @param node [ActiveContext::Query] The query node to transform
        # @return [Hash] The Elasticsearch query
        # @example
        #   Processor.transform(ActiveContext::Query.filter(status: 'active'))
        def self.transform(node)
          new.process(node)
        end

        # Processes a query node and returns the corresponding Elasticsearch query
        #
        # @param node [ActiveContext::Query] The query node to process
        # @return [Hash] The Elasticsearch query
        # @raise [ArgumentError] If the query type is not supported
        def process(node)
          case node.type
          when :filter  then process_filter(node.value)
          when :prefix  then process_prefix(node.value)
          when :or      then process_or(node)
          when :and     then process_and(node.children)
          when :knn     then process_knn(node)
          when :limit   then process_limit(node)
          else
            raise ArgumentError, "Unsupported node type: #{node.type}"
          end
        end

        private

        # Processes filter conditions into term queries
        #
        # @param conditions [Hash] The filter conditions
        # @return [Hash] The bool query with term clauses
        def process_filter(conditions)
          build_bool_query(:must) do |queries|
            conditions.each do |field, value|
              queries << { term: { field => value } }
            end
          end
        end

        # Processes prefix conditions into prefix queries
        #
        # @param conditions [Hash] The prefix conditions
        # @return [Hash] The bool query with prefix clauses
        def process_prefix(conditions)
          build_bool_query(:must) do |queries|
            conditions.each do |field, value|
              queries << { prefix: { field => value } }
            end
          end
        end

        # Processes OR conditions, handling special case for KNN
        #
        # @param node [ActiveContext::Query] The OR query node
        # @return [Hash] The bool query with should clauses
        def process_or(node)
          if contains_knn?(node)
            process_or_with_knn(node)
          else
            process_simple_or(node.children)
          end
        end

        # Processes simple OR conditions without KNN
        #
        # @param children [Array<ActiveContext::Query>] The child queries
        # @return [Hash] The bool query with should clauses
        def process_simple_or(children)
          build_bool_query(:should, minimum_should_match: 1) do |queries|
            children.each do |child|
              queries << extract_query(process(child))
            end
          end
        end

        # Processes OR conditions that include a KNN query
        #
        # @param node [ActiveContext::Query] The OR query node
        # @return [Hash] The combined KNN and bool query
        def process_or_with_knn(node)
          knn_child = find_knn_child(node)
          other_conditions = build_or_conditions(node, knn_child)
          knn_query = process_knn(knn_child)

          return knn_query if other_conditions.empty?

          build_bool_query(:must) do |queries|
            queries << extract_query(knn_query)
            queries << extract_query(other_conditions)
          end
        end

        # Processes AND conditions
        #
        # @param children [Array<ActiveContext::Query>] The child queries
        # @return [Hash] The bool query with must clauses
        def process_and(children)
          build_bool_query(:must) do |queries|
            children.each do |child|
              queries << extract_query(process(child))
            end
          end
        end

        # Processes KNN query, optionally combining with base conditions
        #
        # @param node [ActiveContext::Query] The KNN query node
        # @return [Hash] The KNN query or combined bool query
        def process_knn(node)
          knn_params = node.value
          base_query = node.children.any? ? extract_query(process(node.children.first)) : nil

          k = knn_params[:limit]
          query = {
            knn: {
              field: knn_params[:target],
              query_vector: knn_params[:vector],
              k: k,
              num_candidates: k * 10
            }
          }

          if base_query
            build_bool_query(:must) do |queries|
              queries << base_query
              queries << query
            end
          else
            { query: query }
          end
        end

        # Processes limit by adding size parameter
        #
        # @param node [ActiveContext::Query] The limit query node
        # @return [Hash] The query with size parameter
        def process_limit(node)
          child_query = process(node.children.first)
          child_query.merge(size: node.value)
        end

        # Checks if node contains a KNN query
        #
        # @param node [ActiveContext::Query] The query node to check
        # @return [Boolean] true if contains KNN query
        def contains_knn?(node)
          node.children.any? { |child| child.type == :knn }
        end

        # Finds the KNN child in a query node
        #
        # @param node [ActiveContext::Query] The query node to search
        # @return [ActiveContext::Query, nil] The KNN query node if found
        def find_knn_child(node)
          node.children.find { |child| child.type == :knn }
        end

        # Builds OR conditions excluding KNN query
        #
        # @param node [ActiveContext::Query] The query node
        # @param knn_child [ActiveContext::Query] The KNN child to exclude
        # @return [Hash] The bool query with remaining conditions
        def build_or_conditions(node, knn_child)
          other_queries = node.children.reject { |child| child == knn_child }
          return {} if other_queries.empty?

          build_bool_query(:should, minimum_should_match: 1) do |queries|
            other_queries.each { |child| queries << extract_query(process(child)) }
          end
        end

        # Helper to build bool queries consistently
        #
        # @param type [:must, :should] The bool query type
        # @param minimum_should_match [Integer, nil] Optional minimum matches for should
        # @yield [Array] The array to add query clauses to
        # @return [Hash] The constructed bool query
        def build_bool_query(type, minimum_should_match: nil)
          query = { bool: { type => [] } }
          query[:bool][:minimum_should_match] = minimum_should_match if minimum_should_match

          yield query[:bool][type]

          { query: query }
        end

        # Safely extracts query part from processed result
        #
        # @param processed [Hash] The processed query result
        # @return [Hash] The query part
        def extract_query(processed)
          processed[:query]
        end
      end
    end
  end
end
