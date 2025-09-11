# frozen_string_literal: true

module Ci
  class RetryStuckWaitingCiJobWorker
    include ApplicationWorker

    data_consistency :sticky
    deduplicate :until_executing, including_scheduled: true
    idempotent!

    feature_category :continuous_integration

    def perform(build_id)
      build = Ci::Build.find_by_id(build_id)

      RetryWaitingJobService.new(build).execute
    end
  end
end
