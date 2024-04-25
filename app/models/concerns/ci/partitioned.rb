# frozen_string_literal: true

module Ci
  module Partitioned
    extend ActiveSupport::Concern

    class << self
      def new_partition_required?(latest_partition_id)
        insert_first_partitions!

        create_partitions_102? && Ci::Pipeline::NEXT_PARTITION_VALUE > latest_partition_id
      end

      private

      def insert_first_partitions!
        return unless Feature.enabled?(:ci_partitioning_first_records)

        Ci::Partition.upsert_all(
          [
            { id: Ci::Pipeline::INITIAL_PARTITION_VALUE },
            { id: Ci::Pipeline::SECOND_PARTITION_VALUE },
            { id: Ci::Pipeline::NEXT_PARTITION_VALUE }
          ],
          unique_by: :id
        )
      end

      # This method is evaluated before the stubs are set in place for the test environment
      # so we need to return true to create the partitions.
      def create_partitions_102?
        ::Gitlab.dev_or_test_env? || Feature.enabled?(:ci_create_partitions_102, :instance)
      end
    end
  end
end
