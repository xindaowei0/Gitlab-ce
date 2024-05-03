# frozen_string_literal: true

module Ci
  module Partitionable
    class Organizer
      class << self
        def create_database_partition?(database_partition)
          create_partitions_102? && Ci::Pipeline::NEXT_PARTITION_VALUE > database_partition.values.max
        end

        private

        # This method is evaluated before the stubs are set in place for the test environment
        # so we need to return true to create the partitions.
        def create_partitions_102?
          ::Gitlab.dev_or_test_env? || Feature.enabled?(:ci_create_partitions_102, :instance)
        end
      end
    end
  end
end
