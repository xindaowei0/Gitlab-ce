# frozen_string_literal: true

module Releases
  class ManageEvidenceWorker # rubocop:disable Scalability/IdempotentWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext

    data_consistency :always
    feature_category :release_evidence

    TIMEOUT_EXCEPTIONS = [ActiveRecord::StatementTimeout, ActiveRecord::ConnectionTimeoutError,
      ActiveRecord::AdapterTimeout, ActiveRecord::LockWaitTimeout,
      ActiveRecord::QueryCanceled].freeze

    def perform
      releases = Release.without_evidence.released_within_2hrs

      releases.each_batch(of: 100) do |batch|
        batch.each do |release|
          process_release(release)
        rescue TIMEOUT_EXCEPTIONS => e
          Gitlab::ErrorTracking.track_exception(
            e,
            release_id: release.id,
            project_id: release.project_id
          )
        end
      end
    end

    private

    def process_release(release)
      return unless release.project

      evidence_pipeline = find_evidence_pipeline(release)

      # perform_at released_at
      ::Releases::CreateEvidenceWorker.perform_async(release.id, evidence_pipeline&.id)
    end

    def find_evidence_pipeline(release)
      use_replica(release) do
        Releases::EvidencePipelineFinder.new(release.project, tag: release.tag).execute
      end
    end

    def use_replica(release, &)
      ::Gitlab::Database::LoadBalancing::SessionMap
        .current(release.load_balancer)
        .use_replicas_for_read_queries(&)
    end
  end
end
