# frozen_string_literal: true

class ExpireBuildArtifactsWorker
  include ApplicationWorker
  include CronjobQueue

  # rubocop: disable CodeReuse/ActiveRecord
  def perform
    if Feature.enabled?(:ci_new_expire_job_artifacts_logic)
      Ci::DestroyExpiredJobArtifactsService
        .execute(Time.now, run_limit: 45.minutes)
    else
      Rails.logger.info 'Scheduling removal of build artifacts'

      build_ids = Ci::Build.with_expired_artifacts.pluck(:id)
      build_ids = build_ids.map { |build_id| [build_id] }

      ExpireBuildInstanceArtifactsWorker.bulk_perform_async(build_ids)
    end
  end
  # rubocop: enable CodeReuse/ActiveRecord
end
