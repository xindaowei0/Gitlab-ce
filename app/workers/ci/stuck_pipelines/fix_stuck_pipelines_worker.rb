# frozen_string_literal: true

module Ci
  module StuckPipelines
    class FixStuckPipelinesWorker
      include ApplicationWorker
      include ExclusiveLeaseGuard

      idempotent!

      # rubocop:disable Scalability/CronWorkerContext
      # This is an instance-wide cleanup query, so there's no meaningful
      # scope to consider this in the context of.
      include CronjobQueue
      # rubocop:enable Scalability/CronWorkerContext

      data_consistency :always
      feature_category :continuous_integration
      urgency :low

      def perform
        try_obtain_lease do
          result = Ci::StuckPipelines::FixStuckPipelinesService.new.execute

          log_extra_metadata_on_done(:stuck_pipelines_fixed, result[:stuck_pipelines_fixed])
        end
      end

      private

      def lease_timeout
        30.minutes
      end
    end
  end
end
