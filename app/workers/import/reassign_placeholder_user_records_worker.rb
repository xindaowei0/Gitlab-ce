# frozen_string_literal: true

module Import
  class ReassignPlaceholderUserRecordsWorker
    include ApplicationWorker
    include Gitlab::Utils::StrongMemoize
    include Gitlab::Database::HealthStatus::Indicators

    DatabaseHealthStatusChecker = Struct.new(:id, :job_class_name)

    idempotent!
    data_consistency :sticky
    feature_category :importers
    deduplicate :until_executed
    sidekiq_options retry: 5, dead: false
    sidekiq_options max_retries_after_interruption: 20

    # TODO: Remove with https://gitlab.com/gitlab-org/gitlab/-/issues/504995
    concurrency_limit -> { 4 }

    sidekiq_retries_exhausted do |msg, exception|
      new.perform_failure(exception, msg['args'])
    end

    def perform(import_source_user_id, params = {})
      @import_source_user = Import::SourceUser.find_by_id(import_source_user_id)
      @reassigned_by_user = User.find_by_id(import_source_user.reassigned_by_user_id)

      if Feature.enabled?(:reassignment_throttling, reassigned_by_user)
        throttle_reassignment(import_source_user_id, params)
      end

      return unless import_source_user_valid?

      Import::ReassignPlaceholderUserRecordsService.new(import_source_user).execute
      Import::DeletePlaceholderUserWorker.perform_async(import_source_user.id)
    end

    def perform_failure(exception, import_source_user_id)
      @import_source_user = Import::SourceUser.find_by_id(import_source_user_id)

      log_and_fail_reassignment(exception)
    end

    private

    attr_reader :import_source_user, :reassigned_by_user

    def throttle_reassignment(import_source_user_id, params)
      worker_job_id = jid
      worker_class_name = self.class.name

      health_context = Gitlab::Database::HealthStatus::Context.new(
        DatabaseHealthStatusChecker.new(worker_job_id, worker_class_name),
        Gitlab::Database.database_base_models[:main].connection,
        nil,
        :main
      )

      signals = Gitlab::Database::HealthStatus.evaluate(health_context)

      return unless signals.any?(&:stop?)

      self.class.perform_in(1.minute, import_source_user_id, params)

      ServiceResponse.error(
        message: s_('Import|Rescheduling placeholder user records reassignment worker'),
        reason: :database_health,
        payload: import_source_user
      )
    end

    def import_source_user_valid?
      return true if import_source_user && import_source_user.reassignment_in_progress?

      ::Import::Framework::Logger.warn(
        message: 'Unable to begin reassignment because Import source user has an invalid status or does not exist',
        source_user_id: import_source_user&.id
      )

      false
    end

    def log_and_fail_reassignment(exception)
      ::Import::Framework::Logger.error(
        message: 'Failed to reassign placeholder user',
        error: exception.message,
        source_user_id: import_source_user&.id
      )

      import_source_user.fail_reassignment!
    end
  end
end
