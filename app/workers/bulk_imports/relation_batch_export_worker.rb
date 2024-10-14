# frozen_string_literal: true

module BulkImports
  class RelationBatchExportWorker
    include ApplicationWorker
    include Gitlab::Utils::StrongMemoize

    PERFORM_DELAY = 1.minute

    idempotent!
    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency
    feature_category :importers
    sidekiq_options status_expiration: StuckExportJobsWorker::EXPORT_JOBS_EXPIRATION, retry: 6
    worker_resource_boundary :memory

    sidekiq_retries_exhausted do |job, exception|
      batch = BulkImports::ExportBatch.find(job['args'][1])
      portable = batch.export.portable

      Gitlab::ErrorTracking.track_exception(exception, portable_id: portable.id, portable_type: portable.class.name)

      batch.update!(status_event: 'fail_op', error: exception.message.truncate(255))
    end

    def perform(user_id, batch_id)
      @user = User.find(user_id)
      @batch = BulkImports::ExportBatch.find(batch_id)

      return self.class.perform_in(PERFORM_DELAY, user_id, batch_id) if max_exports_already_running?

      log_extra_metadata_on_done(:relation, @batch.export.relation)
      log_extra_metadata_on_done(:objects_count, @batch.objects_count)

      RelationBatchExportService.new(@user, @batch).execute
    end

    def max_exports_already_running?
      BulkImports::ExportBatch.started.limit(max_exports).count == max_exports
    end

    strong_memoize_attr def max_exports
      ::Gitlab::CurrentSettings.concurrent_relation_batch_export_limit
    end
  end
end
