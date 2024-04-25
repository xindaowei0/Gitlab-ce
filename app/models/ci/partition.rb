# frozen_string_literal: true

module Ci
  class Partition < Ci::ApplicationRecord
    MAX_PARTITION_SIZE = 100.gigabytes

    validates :status, presence: true

    state_machine :status, initial: :created do
      state :created, value: 0
      state :preparing, value: 1
      state :ready, value: 2
      state :current, value: 3

      event :prepare do
        transition created: :preparing
        transition preparing: :preparing
      end
    end

    def self.next!
      create!(id: last.id.next)
    end

    def self.current
      where(status: 3).first
    end

    def above_threshold?
      Ci::Partitionable.registered_models.any? do |model|
        # Only access the CI database to check if the partitions are above the threshold
        Gitlab::Database::SharedModel.using_connection(model.connection) do
          partition = model.partitioning_strategy.active_partition
          next unless partition.values.include?(id) # rubocop:disable Performance/InefficientHashSearch -- Not a hash

          partition.data_size > MAX_PARTITION_SIZE
        end
      end
    end
  end
end
