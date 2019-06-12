# frozen_string_literal: true

# Concern for querying columns with specific case sensitivity handling.
module CaseSensitivity
  extend ActiveSupport::Concern

  class_methods do
    # Queries the given columns regardless of the casing used.
    #
    # Unlike other ActiveRecord methods this method only operates on a Hash.
    def iwhere(params)
      iwhere_for(self, arel_table, params)
    end

    private

    def iwhere_for(criteria, table, params)
      params.each do |key, value|
        criteria = case value
                   when Hash
                     iwhere_for(criteria, Arel::Table.new(key), value)
                   when Array
                     criteria.where(value_in(table[key], value))
                   else
                     criteria.where(value_equal(table[key], value))
                   end
      end

      criteria
    end

    def value_equal(column, value)
      lower_value = lower_value(value)

      lower_column(column).eq(lower_value).to_sql
    end

    def value_in(column, values)
      lower_values = values.map do |value|
        lower_value(value)
      end

      lower_column(column).in(lower_values).to_sql
    end

    def lower_value(value)
      return value if Gitlab::Database.mysql?

      Arel::Nodes::NamedFunction.new('LOWER', [Arel::Nodes.build_quoted(value)])
    end

    def lower_column(column)
      return column if Gitlab::Database.mysql?

      column.lower
    end
  end
end
