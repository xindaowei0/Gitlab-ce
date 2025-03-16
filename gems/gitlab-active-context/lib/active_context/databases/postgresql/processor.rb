# frozen_string_literal: true

module ActiveContext
  module Databases
    module Postgresql
      class Processor
        include ActiveContext::Databases::Concerns::Processor

        # Transforms a query node into PostgreSQL query
        #
        # @param collection [String] The collection name
        # @param node [ActiveContext::Query] The query node to transform
        # @return [String] The sanitized PostgreSQL query
        # @raise [ArgumentError] If the query type is not supported
        # @example
        #   Processor.transform(ActiveContext::Query.filter(status: 'active'))
        def self.transform(collection, node)
          result = new(collection).process(node)
          complete_sql(collection, result)
        end

        def self.complete_sql(collection, result)
          return result if result.start_with?("SELECT * FROM ")
          "SELECT * FROM #{connection.quote_table_name(collection)} WHERE #{result}"
        end

        def self.connection
          ActiveRecord::Base.connection
        end

        def initialize(collection)
          @collection = collection
        end

        # Processes a query node and returns the corresponding PostgreSQL code
        #
        # @param node [ActiveContext::Query] The query node to process
        # @return [String] The PostgreSQL code
        # @raise [ArgumentError] If the query type is not supported
        def process(node)
          case node.type
          when :filter then process_filter(node.value)
          when :prefix then process_prefix(node.value)
          when :and    then process_and(node.children)
          when :or     then process_or(node)
          when :knn    then process_knn(node)
          when :limit  then process_limit(node)
          else
            raise ArgumentError, "Unsupported node type: #{node.type}"
          end
        end

        private

        attr_reader :collection

        def connection
          self.class.connection
        end

        def process_filter(conditions)
          conditions.map do |key, value|
            quoted_column = connection.quote_column_name(key)

            if value.is_a?(Array)
              "#{quoted_column} IN (#{value.map { |v| connection.quote(v) }.join(', ')})"
            else
              "#{quoted_column} = #{connection.quote(value)}"
            end
          end.join(" AND ")
        end

        def process_prefix(conditions)
          conditions.map do |key, value|
            "#{connection.quote_column_name(key)} LIKE #{connection.quote("#{value}%")}"
          end.join(" AND ")
        end

        def process_and(children)
          children.map { |child| "(#{process(child)})" }.join(" AND ")
        end

        def process_or(node)
          contains_knn?(node) ? process_or_with_knn(node) : process_simple_or(node.children)
        end

        def contains_knn?(node)
          node.children.any? { |child| child.type == :knn }
        end

        def process_simple_or(children)
          children.map { |child| "(#{process(child)})" }.join(" OR ")
        end

        def process_or_with_knn(node)
          knn_child = find_knn_child(node)
          conditions = build_or_conditions(node, knn_child)
          build_knn_query(knn_child, conditions)
        end

        def find_knn_child(node)
          node.children.find { |child| child.type == :knn }
        end

        def build_or_conditions(node, knn_child)
          conditions = node.children
            .reject { |child| child == knn_child }
            .map { |child| "(#{process(child)})" }
            .join(" OR ")

          conditions.empty? ? "" : "WHERE #{conditions}"
        end

        def process_knn(node)
          conditions = node.children.any? ? "WHERE #{process(node.children.first)}" : ""
          build_knn_query(node, conditions)
        end

        def build_knn_query(node, conditions)
          quoted_table_name = connection.quote_table_name(collection)
          quoted_column = connection.quote_column_name(node.value[:target])
          quoted_vector = connection.quote("[#{node.value[:vector].join(',')}]")
          quoted_limit = connection.quote(node.value[:limit])

          [
            "SELECT * FROM #{quoted_table_name}",
            conditions,
            "ORDER BY #{quoted_column} <-> #{quoted_vector}",
            "LIMIT #{quoted_limit}"
          ].reject(&:empty?).join(" ")
        end

        def process_limit(node)
          child = node.children.first
          child_result = process(child)
          inner_sql = self.class.complete_sql(collection, child_result)
          quoted_limit = connection.quote(node.value)

          "SELECT * FROM (#{inner_sql}) subq LIMIT #{quoted_limit}"
        end
      end
    end
  end
end
