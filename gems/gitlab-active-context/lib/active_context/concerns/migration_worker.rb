# frozen_string_literal: true

module ActiveContext
  module Concerns
    module MigrationWorker
      extend ActiveSupport::Concern

      RE_ENQUEUE_DELAY = 30.seconds
      LOCK_TIMEOUT = 30.minutes
      LOCK_SLEEP_SEC = 2
      LOCK_RETRIES = 10

      def perform
        return false unless preflight_checks

        in_lock(self.class.name.underscore, ttl: LOCK_TIMEOUT, retries: LOCK_RETRIES, sleep_sec: LOCK_SLEEP_SEC) do
          execute_current_migration unless failed_migrations?
        end
      end

      private

      def preflight_checks
        unless ActiveContext::Config.indexing_enabled?
          log 'indexing disabled. Execution is skipped.'
          return false
        end

        unless adapter
          log 'adapter not configured. Execution is skipped.'
          return false
        end

        true
      end

      def failed_migrations?
        if migrations.failed_with_zero_retries_left.any?
          log 'Found failed migrations with no retries left. All future migrations will be halted. Exiting'
          return true
        end

        false
      end

      def execute_current_migration
        migration_record = migrations.current

        unless migration_record
          log 'No pending migrations to process'
          return true
        end

        process_migration!(migration_record)

        true
      end

      def process_migration!(migration_record)
        migration_record.mark_as_started!

        migration_class = migration_record.migration_class

        unless migration_class
          log "Migration class for version #{migration_record.version} not found"
          return
        end

        migration_instance = migration_class.new

        log "Starting migration #{migration_record.version}"

        migration_instance.migrate!

        if migration_instance.all_operations_completed?
          log "Marking migration #{migration_record.version} as completed"
          migration_record.mark_as_completed!
        else
          log "Migration #{migration_record.version} partially completed, re-enqueueing worker"
          re_enqueue_worker
        end
      rescue StandardError => e
        migration_record.mark_as_failed!(e)
        log "Migration #{migration_record.version} failed: #{e.message}. Retries left: #{migration_record.retries_left}"
      end

      def log(message)
        ActiveContext::Config.logger.info(structured_payload(message: "#{self.class}: #{message}"))
      end

      def re_enqueue_worker
        self.class.perform_in(RE_ENQUEUE_DELAY)
      end

      def migrations
        adapter.connection.migrations
      end

      def adapter
        @adapter ||= ActiveContext.adapter
      end
    end
  end
end
