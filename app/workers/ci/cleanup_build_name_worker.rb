# frozen_string_literal: true

module Ci
  class CleanupBuildNameWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- does not perform work scoped to a context

    urgency :low
    idempotent!
    deduplicate :until_executed, including_scheduled: true
    feature_category :continuous_integration
    data_consistency :sticky
    concurrency_limit -> { 1 }

    BATCH_SIZE = 1000
    CUT_OFF_DATE = 3.months.ago

    # rubocop:disable CodeReuse/ActiveRecord -- specialized delete queries not suitable on model level
    def perform
      return unless build_id_to_delete_before

      Ci::BuildName.where(build_id: ..build_id_to_delete_before).each_batch(of: BATCH_SIZE) do |batch|
        batch.delete_all
      end
    end

    private

    # We use success here to utilize existing index. As this deletion only needs to be approximate
    # we can be lenient on the criteria
    def build_id_to_delete_before
      @id ||= Ci::Build.success.created_before(CUT_OFF_DATE).order([status: :desc, created_at: :desc])
        .limit(1).first&.id
    end
    # rubocop:enable CodeReuse/ActiveRecord
  end
end
