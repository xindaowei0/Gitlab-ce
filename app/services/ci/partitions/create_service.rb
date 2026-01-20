# frozen_string_literal: true

module Ci
  module Partitions
    class CreateService
      HEADROOM_PARTITIONS = 2

      def initialize(partition)
        @partition = partition
      end

      def execute
        return unless partition

        Ci::Partition.create_next! if should_create_next?
      end

      private

      attr_reader :partition

      def should_create_next?
        should_create_based_on_strategy? && headroom_available?
      end

      def should_create_based_on_strategy?
        case ::Gitlab::CurrentSettings.ci_partitions_creation_strategy
        when 'time'
          partition.should_create_based_on_time?
        when 'size'
          partition.above_threshold?
        else
          false
        end
      end

      def headroom_available?
        Ci::Partition.id_after(partition.id).count < HEADROOM_PARTITIONS
      end
    end
  end
end
