# frozen_string_literal: true

module Ci
  module Partitions
    class SyncService
      def initialize(partition)
        @partition = partition
      end

      def execute
        return unless Feature.enabled?(:ci_partitioning_automation, :instance)
        return unless partition

        sync_available_partitions_statuses
        write_to_next_partition if above_threshold?
      end

      private

      attr_reader :partition

      def above_threshold?
        partition.above_threshold?(Ci::Partition::MAX_PARTITION_SIZE)
      end

      def sync_available_partitions_statuses
        Ci::Partition.id_after(partition.id).each do |partition|
          partition.ready! if partition.all_partitions_exist?
        end
      end

      def write_to_next_partition
        partition.switch!
      end
    end
  end
end
