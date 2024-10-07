# frozen_string_literal: true

module Gitlab
  module SidekiqLogging
    class ResourceUsageLimitLogger
      include Singleton
      include LogsJobs

      def exceed_limit_log(job, key, limit)
        payload = parse_job(job)
        payload['job_status'] = 'exceeded_quota'
        payload['message'] = "#{base_message(payload)}: exceeded limit of #{limit} for: #{key}"

        Sidekiq.logger.info payload
      end

      def throttling_worker(worker_name, type)
        payload = parse_job(job)
        payload['throttling_type'] = type
        payload['throttled_worker_class'] = worker_name
        payload['message'] = "#{base_message(payload)}: throttling worker #{worker_name}"

        Sidekiq.logger.info payload
      end
    end
  end
end
