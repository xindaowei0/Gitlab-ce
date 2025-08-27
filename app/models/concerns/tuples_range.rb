# frozen_string_literal: true

module TuplesRange # rubocop:disable Gitlab/BoundedContexts -- this is not a bounded context
  extend ActiveSupport::Concern

  class_methods do
    def in_tuples_range(range, columns: primary_key)
      raw_columns = Array.wrap(columns).map do |k|
        "#{table_name}.#{k}"
      end.join(',')
      raw_range = raw_tuples_range(range, columns: columns)
      # rubocop:disable GitlabSecurity/SqlInjection -- no user inputs
      if raw_range.begin
        result = where("(#{raw_columns}) >= (#{raw_range.begin.map do |v|
          connection.quote(v)
        end.join(',')})")
      end

      if raw_range.end
        result = result.where("(#{raw_columns}) <= (#{raw_range.end.map do |v|
          connection.quote(v)
        end.join(',')})")
      end
      # rubocop:enable GitlabSecurity/SqlInjection

      result
    end

    def raw_tuples_range(range, columns: primary_key)
      raw_begin = range.begin
      raw_end = range.end

      # with composite key, transform enums to raw values (eg. tiny ints)
      return unless columns.is_a?(Array)

      if raw_begin
        raw_begin = raw_begin.each_with_index.map do |v, i|
          column = columns[i]
          if column.in?(defined_enums.keys)
            defined_enums[column][v]
          else
            v
          end
        end
      end

      return unless raw_end

      raw_end = raw_end.each_with_index.map do |v, i|
        column = columns[i]
        if column.in?(defined_enums.keys)
          defined_enums[column][v]
        else
          v
        end
      end

      raw_begin..raw_end
    end
  end
end
