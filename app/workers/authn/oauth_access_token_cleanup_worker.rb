# frozen_string_literal: true

module Authn
  class OauthAccessTokenCleanupWorker
    include ApplicationWorker

    MAX_RUNTIME = 3.minutes
    REQUEUE_DELAY = 2.minutes
    ITERATION_DELAY = 0.1
    BATCH_SIZE = 1000

    idempotent!
    deduplicate :until_executed
    data_consistency :delayed
    feature_category :system_access
    concurrency_limit -> { 1 }
    def perform
      return unless Feature.enabled?(:cleanup_access_tokens, :instance)

      runtime_limiter = Gitlab::Metrics::RuntimeLimiter.new(MAX_RUNTIME)

      OauthAccessToken.each_batch(of: BATCH_SIZE) do |tokens|
        deleted_count = tokens.expired.or(tokens.revoked).delete_all

        break if deleted_count == 0

        self.class.perform_in(REQUEUE_DELAY) && break if runtime_limiter.over_time?

        sleep ITERATION_DELAY
      end
    end
  end
end
