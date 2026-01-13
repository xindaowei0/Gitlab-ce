# frozen_string_literal: true

# rubocop:disable Sidekiq/EnforceDatabaseHealthSignalDeferral -- TBD

module Cells
  class RecordsVerificationWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- context is not needed

    sidekiq_options retry: 3

    data_consistency :sticky
    feature_category :cell
    urgency :low
    queue_namespace :cronjob
    idempotent!

    def perform
      result = Cells::Records::VerificationService.new.execute

      log_hash_metadata_on_done(
        message: 'Records verification completed',
        feature_category: :cell
      )
    rescue StandardError => e
      Gitlab::ErrorTracking.track_exception(e, feature_category: :cell)
      raise
    end
  end
end
# rubocop:enable Sidekiq/EnforceDatabaseHealthSignalDeferral
