# frozen_string_literal: true

module Authn
  module DataRetention
    class AuthenticationEventArchiveWorker
      include ApplicationWorker
      include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- does not require context

      idempotent!
      deduplicate :until_executing, including_scheduled: true
      data_consistency :sticky
      feature_category :system_access
      concurrency_limit -> { 1 }
      defer_on_database_health_signal :gitlab_main, [:authentication_events], 5.minutes

      MAX_RUNTIME = 3.minutes
      REQUEUE_DELAY = 3.minutes
      ITERATION_DELAY = 0.1
      BATCH_SIZE = 10_000

      def perform
        return unless Feature.enabled?(:archive_authentication_events, :instance)

        runtime_limiter = Gitlab::Metrics::RuntimeLimiter.new(MAX_RUNTIME)
        total_archived_count = 0

        AuthenticationEvent
          .created_before(retention_period_cutoff)
          .each_batch(of: BATCH_SIZE, column: :id) do |batch|
          sql = <<~SQL
                    WITH deleted_records AS (
                        DELETE FROM authentication_events
                        WHERE id IN (#{batch.select(:id).to_sql})
                        RETURNING *
                    )
                    INSERT INTO authentication_event_archived_records
                      (id, created_at, user_id, result, ip_address, provider, user_name, archived_at)
                    SELECT
                      id, created_at, user_id, result, ip_address, provider, user_name, CURRENT_TIMESTAMP as archived_at
                    FROM deleted_records
          SQL

          count = connection.execute(sql).cmd_tuples
          total_archived_count += count

          log_archived(count)

          sleep ITERATION_DELAY

          if runtime_limiter.over_time?
            self.class.perform_in(REQUEUE_DELAY)
            break
          end
        end

        log_extra_metadata_on_done(:result, {
          over_time: runtime_limiter.was_over_time?,
          total_archived: total_archived_count,
          cutoff_time: retention_period_cutoff
        })
      end

      private

      def connection
        @connection ||= AuthenticationEvent.connection
      end

      def log_archived(count)
        return if count == 0

        Gitlab::AppLogger.info(
          class: self.class.name,
          message: "Archived #{count} authentication events",
          cutoff_time: retention_period_cutoff
        )
      end

      def retention_period_cutoff
        1.year.ago.beginning_of_day
      end
    end
  end
end
