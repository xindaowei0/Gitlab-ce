# frozen_string_literal: true

module Ci
  class DestroyExpiredJobArtifactsService < BaseService
    BATCH_SIZE = 100
    RUN_LIMIT = 45.minutes

    def self.execute
      start = Time.now

      loop do
        artifacts = Ci::JobArtifact
          .where("expire_at < (?)", Time.now).limit(BATCH_SIZE).to_a

        break if artifacts.empty?
        break if (Time.now - start) > RUN_LIMIT

        artifacts.each do |artifact|
          begin
            artifact.destroy
          rescue => e
            Gitlab::Sentry.track_exception(e, extra: { job_artifact_id: artifact.id })
          end
        end
      end
    end
  end
end
