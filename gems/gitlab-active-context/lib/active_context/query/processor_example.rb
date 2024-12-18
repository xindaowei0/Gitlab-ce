# frozen_string_literal: true

module ActiveContext
  class Query
    class ProcessorExample
      # WARNING: This is a toy example processor that is NOT safe for production use.
      # It is vulnerable to SQL injection attacks because it directly interpolates user input into SQL strings.
      # For a production-safe implementation, please use proper SQL parameter binding
      # (see ActiveRecord::Sanitization, PG::Connection#exec_params, etc.)
      #
      # Examples of vulnerabilities:
      # - Direct string interpolation of values (e.g., "#{k} = '#{v}'")
      # - Unquoted identifiers (column names)
      # - Direct interpolation of arrays and limits
      def self.to_sql(node)
        case node.type
        when :filter
          node.value.map { |k, v| "#{k} = '#{v}'" }.join(" AND ")
        when :prefix
          node.value.map { |k, v| "#{k} LIKE '#{v}%'" }.join(" AND ")
        when :or
          subqueries = node.children.map do |child|
            if child.type == :knn
              # For KNN within OR, wrap in a subquery to handle ORDER BY and LIMIT properly
              target = child.value[:target]
              vector = child.value[:vector]
              limit = child.value[:limit]
              "(SELECT * FROM items ORDER BY #{target} <-> '[#{vector.join(',')}]' LIMIT #{limit})"
            else
              "(#{to_sql(child)})"
            end
          end
          subqueries.join(" OR ")
        when :and
          node.children.map { |child| "(#{to_sql(child)})" }.join(" AND ")
        when :knn
          target = node.value[:target]
          vector = node.value[:vector]
          limit = node.value[:limit]

          base_sql = if node.children.any?
                       "(#{to_sql(node.children.first)}) AND "
                     else
                       ""
                     end

          "#{base_sql}ORDER BY #{target} <-> '[#{vector.join(',')}]' LIMIT #{limit}"
        when :limit
          "#{to_sql(node.children.first)} LIMIT #{node.value}"
        else
          raise "Unknown node type: #{node.type}"
        end
      end
    end
  end
end
