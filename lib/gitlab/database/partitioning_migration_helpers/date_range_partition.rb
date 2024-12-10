# frozen_string_literal: true

module Gitlab
  module Database
    module PartitioningMigrationHelpers
      module DateRangePartition
        def create_daterange_partitions(table_name, _column_name, min_date, max_date, strategy: :monthly)
          date_partition = DatePartition.new(table_name, strategy, min_date, max_date)

          min_date = date_partition.lower_bound
          max_date = date_partition.upper_bound

          upper_bound = to_sql_date_literal(min_date)
          create_range_partition_safely(date_partition.initial_partition_name, table_name, 'MINVALUE', upper_bound)

          while min_date < max_date
            partition_name = date_partition.partition_name(min_date)

            next_date = date_partition.next_date(min_date)

            lower_bound = to_sql_date_literal(min_date)
            upper_bound = to_sql_date_literal(next_date)

            create_range_partition_safely(partition_name, table_name, lower_bound, upper_bound)
            min_date = next_date
          end
        end

        def create_range_partitioned_copy(source_table_name, partitioned_table_name, partition_column, primary_keys)
          if table_partitioned?(source_table_name)
            create_partitioned_copy(source_table_name, 'BY RANGE', partitioned_table_name, partition_column,
              primary_keys)
          else
            if table_exists?(partitioned_table_name)
              Gitlab::AppLogger.warn "Partitioned table not created because it already exists " \
                "(this may be due to an aborted migration or similar): table_name: #{partitioned_table_name} "
              return
            end

            tmp_column_name = object_name(partition_column.name, 'partition_key')
            primary_key = primary_keys.first.name

            transaction do
              execute(<<~SQL)
                CREATE TABLE #{partitioned_table_name} (
                  LIKE #{source_table_name} INCLUDING ALL EXCLUDING INDEXES,
                  #{tmp_column_name} #{partition_column.sql_type} NOT NULL,
                  PRIMARY KEY (#{[primary_key, tmp_column_name].join(', ')})
                ) PARTITION BY RANGE (#{tmp_column_name})
              SQL

              remove_column(partitioned_table_name, partition_column.name)
              rename_column(partitioned_table_name, tmp_column_name, partition_column.name)
              change_column_default(partitioned_table_name, primary_key, nil)

              if column_of_type?(partitioned_table_name, primary_key, :integer)
                # Default to int8 primary keys to prevent overflow
                change_column(partitioned_table_name, primary_key, :bigint)
              end
            end
          end
        end

        private

        def create_range_partition(partition_name, table_name, lower_bound, upper_bound)
          execute(<<~SQL)
            CREATE TABLE #{table_for_range_partition(partition_name)} PARTITION OF #{table_name}
            FOR VALUES FROM (#{lower_bound}) TO (#{upper_bound})
          SQL
        end
      end
    end
  end
end
