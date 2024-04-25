# frozen_string_literal: true

module Ci
  class PartitioningWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- No metadata necessary

    feature_category :continuous_integration
    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency -- cron job
    idempotent!

    def perform
      return unless Feature.enabled?(:ci_partitioning_automation)

      Ci::Partition.next! if Ci::Partition.current.above_threshold?
    end
  end
end
