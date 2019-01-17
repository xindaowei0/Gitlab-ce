# frozen_string_literal: true

class DestroyJobArtifactWorker
  include ApplicationWorker
  include PipelineBackgroundQueue

  def perform(job_artifact_id)
    Ci::JobArtifact.find_by_id(job_artifact_id).try do |job_artifact|
      job_artifact.destroy
    end
  end
end
