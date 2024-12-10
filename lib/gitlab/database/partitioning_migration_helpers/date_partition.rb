# frozen_string_literal: true

module Gitlab
  module Database
    module PartitioningMigrationHelpers
      class DatePartition
        attr_reader :strategy, :table_name, :min_date, :max_date

        def initialize(table_name, strategy, min_date, max_date)
          @table_name = table_name
          @strategy = strategy
          @min_date = min_date
          @max_date = max_date
        end

        def initial_partition_name
          if strategy == :daily
            "#{table_name}_00000000"
          else
            "#{table_name}_000000"
          end
        end

        def partition_name(lower_bound)
          if strategy == :daily
            "#{table_name}_#{lower_bound.strftime('%Y%m%d')}"
          else
            "#{table_name}_#{lower_bound.strftime('%Y%m')}"
          end
        end

        def lower_bound
          if strategy == :daily
            min_date.beginning_of_day.to_date
          else
            min_date.beginning_of_month.to_date
          end
        end

        def upper_bound
          if strategy == :daily
            max_date.next_day
          else
            max_date.next_month.beginning_of_month.to_date
          end
        end

        def next_date(lower_bound)
          if strategy == :daily
            lower_bound.next_day
          else
            lower_bound.next_month
          end
        end
      end
    end
  end
end
