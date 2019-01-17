# frozen_string_literal: true

class ExpireBuildArtifactsWorker
  include ApplicationWorker
  include CronjobQueue

  # rubocop: disable CodeReuse/ActiveRecord
  def perform
    Ci::JobArtifact.expired.find_in_batches(batch_size: 100) do |job_artifacts|
      job_artifact_ids = job_artifacts.map { |job_artifact| [job_artifact.id] }

      DestroyJobArtifactWorker.bulk_perform_async(job_artifact_ids)
    end
  end
  # rubocop: enable CodeReuse/ActiveRecord
end
