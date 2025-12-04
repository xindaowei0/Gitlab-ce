# frozen_string_literal: true

module Gitlab
  module Database
    module Partitioning
      module Strategies
        module Time
          class BaseStrategy < Gitlab::Database::Partitioning::Strategies::BaseStrategy
            PARTITION_SUFFIX = '%Y%m%d'

            def current_partitions
              Gitlab::Database::PostgresPartition.for_parent_table(table_name).map do |partition|
                TimePartition.from_sql(table_name, partition.name, partition.condition)
              end
            end

            def extra_partitions
              partitions = current_partitions - desired_partitions
              partitions.reject!(&:holds_data?) if retain_non_empty_partitions

              partitions
            end

            def partition_name(lower_bound)
              suffix = lower_bound&.strftime(self.class::PARTITION_SUFFIX) || '00000000'

              "#{table_name}_#{suffix}"
            end

            private

            def partition_for(upper_bound:, lower_bound: nil)
              TimePartition.new(table_name, lower_bound, upper_bound, partition_name: partition_name(lower_bound))
            end

            def pruning_old_partitions?
              retain_for.present?
            end
          end
        end
      end
    end
  end
end
