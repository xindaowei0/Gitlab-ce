# frozen_string_literal: true

module Analytics
  class QueryProcessor
    def initialize(table_name)
      @query_builder = ClickHouse::QueryBuilder.new(table_name)
      @table = @query_builder.table
    end

    def process(input)
      builder = @query_builder

      # Process dimensions for SELECT and GROUP BY
      builder = apply_dimensions(builder, input[:dimensions])

      # Process metrics for SELECT
      builder = apply_metrics(builder, input[:metrics])

      # Process filters for WHERE
      builder = apply_filters(builder, input[:filter])

      # Process ordering
      builder = apply_ordering(builder, input[:orderBy])

      # Apply limit and offset
      builder = builder.limit(input[:limit]) if input[:limit]
      builder = builder.offset(input[:offset]) if input[:offset]

      builder
    end

    private

    def apply_dimensions(builder, dimensions)
      return builder if dimensions.nil? || dimensions.empty?

      # Get dimension columns for SELECT
      select_fields = dimensions.map do |dim|
        column = dim[:column]
        # todo: this is not working - when reselect applies = @narendran-kannan
        as_name = dim[:as] || column

        if column == as_name
          column.to_sym
        else
          Arel::Nodes::As.new(@table[column], Arel::Nodes::SqlLiteral.new(as_name))
        end
      end

      # Apply SELECT
      result_builder = builder.select(*select_fields)

      # Apply GROUP BY
      group_columns = dimensions.map { |dim| @table[dim[:column]] }
      result_builder.group(*group_columns)
    end

    def apply_metrics(builder, metrics)
      return builder if metrics.nil? || metrics.empty?

      metric_fields = metrics.map do |metric|
        function = metric[:function]
        column = metric[:column] || '*'
        as_name = metric[:as] || "#{function}_#{column}".gsub(/[()\.]/, '_')

        # Handle function types
        if function == "count" && column == '*'
          count_star = Arel::Nodes::NamedFunction.new('count', [Arel.star])
          Arel::Nodes::As.new(count_star, Arel::Nodes::SqlLiteral.new(as_name))
        elsif function == "countIf"
          condition = build_condition_node(metric[:condition])
          count_if = Arel::Nodes::NamedFunction.new('countIf', [condition])
          Arel::Nodes::As.new(count_if, Arel::Nodes::SqlLiteral.new(as_name))
        elsif function.include?("(") # Functions with parameters like quantile(0.95)
          Arel::Nodes::SqlLiteral.new("#{function}(#{column}) AS #{as_name}")
        else
          func = Arel::Nodes::NamedFunction.new(function, [@table[column]])
          Arel::Nodes::As.new(func, Arel::Nodes::SqlLiteral.new(as_name))
        end
      end

      builder.select(*metric_fields)
    end

    def apply_filters(builder, filters)
      return builder if filters.nil? || filters.empty?

      result_builder = builder

      filters.each do |filter|
        column = filter[:column]
        operator = filter[:operator]
        value = filter[:value]

        condition = case operator.upcase
                    when '='
                      @table[column].eq(value)
                    when '!='
                      @table[column].not_eq(value)
                    when '>'
                      @table[column].gt(value)
                    when '>='
                      @table[column].gteq(value)
                    when '<'
                      @table[column].lt(value)
                    when '<='
                      @table[column].lteq(value)
                    when 'IN'
                      @table[column].in(value)
                    when 'LIKE'
                      Arel::Nodes::NamedFunction.new(
                        'like',
                        [@table[column], Arel::Nodes::SqlLiteral.new("'#{value}'")]
                      )
                    else
                      # For unsupported operators, use SQL literal
                      Arel::Nodes::SqlLiteral.new("#{column} #{operator} #{format_value(value)}")
                    end

        result_builder = result_builder.where(condition)
      end

      result_builder
    end

    def apply_ordering(builder, order_by)
      return builder if order_by.nil? || order_by.empty?

      result_builder = builder

      order_by.each do |order_group|
        order_group.each do |order|
          column = order[:column]
          direction = order[:desc] ? :desc : :asc

          # Check if this is an aggregated metric (not a table column)
          if is_aggregated_metric?(column)
            puts "Column: #{column}, Direction: #{direction.to_s.upcase}"
            # For aggregated metrics, use a SQL literal instead of a table column reference
            order_expr = "#{column} #{direction.to_s.upcase}"
            result_builder = result_builder.order_by_raw_sql(order_expr)
          else
            # For regular table columns, use the existing order method
            result_builder = result_builder.order(column, direction)
          end
        end
      end

      result_builder
    end

    # Helper method to determine if a column is an aggregated metric
    def is_aggregated_metric?(_column)
      true # this is not working - need to check todo: @narendran-kannan
    end

    def build_condition_node(conditions)
      return Arel.sql('1') if conditions.nil? || conditions.empty?

      nodes = conditions.map do |condition|
        column = condition[:column]
        operator = condition[:operator]
        value = condition[:value]

        case operator
        when '='
          @table[column].eq(value)
        when '!='
          @table[column].not_eq(value)
        when '>'
          @table[column].gt(value)
        when '>='
          @table[column].gteq(value)
        when '<'
          @table[column].lt(value)
        when '<='
          @table[column].lteq(value)
        when 'IN'
          @table[column].in(value)
        else
          Arel::Nodes::SqlLiteral.new("#{column} #{operator} #{format_value(value)}")
        end
      end

      # Combine conditions with AND
      # check if we can provide OR condition here.
      nodes.reduce do |combined, node|
        Arel::Nodes::And.new(combined, node)
      end
    end

    def format_value(value)
      if value.is_a?(String)
        "'#{value}'"
      else
        value.to_s
      end
    end
  end
end
