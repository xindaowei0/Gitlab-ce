# frozen_string_literal: true

module BulkImports
  class UserContributionsExportWorker
    include ApplicationWorker

    idempotent!
    data_consistency :sticky
    feature_category :importers

    REENQUEUE_DELAY = 5.seconds
    EXPORT_TIMEOUT = 6.hours

    def perform(portable_id, portable_class, user_id, enqueued_at = nil)
      @portable = portable_class.classify.constantize.find(portable_id)
      @user_id = user_id
      @enqueued_at = enqueued_at || Time.current

      # wait for all other exports to finish so that all contributions will be present
      return if user_contributions_export_exists?
      return log_error('A dependent export has failed or timed out') if exports_have_failed?
      return log_error('No other exports were created for more than 6 hours') if job_stuck_without_exports?
      return re_enqueue if exports_still_processing?

      UserContributionRelationExportService.new(@user_id, @portable, @jid).execute
    end

    private

    attr_reader :portable, :user_id, :enqueued_at

    def no_exports?
      portable.bulk_import_exports.empty?
    end

    def started_exports
      Export.by_status_and_portable(BulkImports::Export::STARTED, portable)
    end

    def exports_have_failed?
      export_failed = Export.by_status_and_portable(BulkImports::Export::FAILED, portable).any?
      export_timed_out = started_exports.detect { |export| export.updated_at < EXPORT_TIMEOUT.ago }.present?
      export_failed || export_timed_out
    end

    def job_stuck_without_exports?
      no_exports? && enqueued_at < EXPORT_TIMEOUT.ago
    end

    def user_contributions_export_exists?
      Export.by_relation_and_portable(BulkImports::FileTransfer::BaseConfig::USER_CONTRIBUTIONS_RELATION, portable).any?
    end

    def exports_still_processing?
      started_exports.any? || no_exports?
    end

    def re_enqueue
      self.class.perform_in(REENQUEUE_DELAY.ago, portable.id, portable.class.name, user_id, enqueued_at)
    end

    def log_base_data
      log = { importer: 'gitlab_migration' }
      log.merge!(Gitlab::ImportExport::LogUtil.exportable_to_log_payload(portable))
      log
    end

    def log_error(reason)
      message = "Unable to begin user_contributions export: #{reason}"
      Gitlab::Export::Logger.error(message: message, **log_base_data)
    end
  end
end
