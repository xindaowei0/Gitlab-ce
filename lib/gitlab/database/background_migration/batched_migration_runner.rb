# frozen_string_literal: true

module Gitlab
  module Database
    module BackgroundMigration
      class BatchedMigrationRunner
        FailedToFinalize = Class.new(RuntimeError)

        def self.finalize(job_class_name, table_name, column_name, job_arguments, connection:)
          new(connection: connection).finalize(job_class_name, table_name, column_name, job_arguments)
        end

        def initialize(connection:, migration_wrapper: BatchedMigrationWrapper.new(connection: connection))
          @connection = connection
          @migration_wrapper = migration_wrapper
        end

        # Runs the next batched_job for a batched_background_migration.
        #
        # The batch bounds of the next job are calculated at runtime, based on the migration
        # configuration and the bounds of the most recently created batched_job. Updating the
        # migration configuration will cause future jobs to use the updated batch sizes.
        #
        # The job instance will automatically receive a set of arguments based on the migration
        # configuration. For more details, see the BatchedMigrationWrapper class.
        #
        # Note that this method is primarily intended to called by a scheduled worker.
        def run_migration_job(active_migration)
          if next_batched_job = find_or_create_next_batched_job(active_migration)
            migration_wrapper.perform(next_batched_job)

            adjust_migration(active_migration)

            active_migration.failure! if next_batched_job.failed? && active_migration.should_stop?
          else
            finish_active_migration(active_migration)
          end
        end

        # Runs all remaining batched_jobs for a batched_background_migration.
        #
        # This method is intended to be used in a test/dev environment to execute the background
        # migration inline. It should NOT be used in a real environment for any non-trivial migrations.
        def run_entire_migration(migration)
          unless Rails.env.development? || Rails.env.test?
            raise 'this method is not intended for use in real environments'
          end

          run_migration_while(migration, :active)
        end

        # Finalize migration for given configuration.
        #
        # If the migration is already finished, do nothing. Otherwise change its status to `finalizing`
        # in order to prevent it being picked up by the background worker. Perform all pending jobs,
        # then keep running until migration is finished.
        def finalize(job_class_name, table_name, column_name, job_arguments)
          migration = BatchedMigration.find_for_configuration(
            Gitlab::Database.gitlab_schemas_for_connection(connection),
            job_class_name, table_name, column_name, job_arguments
          )

          configuration = {
            job_class_name: job_class_name,
            table_name: table_name,
            column_name: column_name,
            job_arguments: job_arguments
          }

          if migration.nil?
            Gitlab::AppLogger.warn "Could not find batched background migration for the given configuration: #{configuration}"
          elsif migration.finished?
            Gitlab::AppLogger.warn "Batched background migration for the given configuration is already finished: #{configuration}"
          else
            migration.reset_attempts_of_blocked_jobs!

            migration.finalize!
            migration.batched_jobs.with_status(:pending).each { |job| migration_wrapper.perform(job) }

            run_migration_while(migration, :finalizing)

            error_message = "Batched migration #{migration.job_class_name} could not be completed and a manual action is required."\
                            "Check the admin panel at (`/admin/background_migrations`) for more details."

            raise FailedToFinalize, error_message unless migration.finished?
          end
        end

        private

        attr_reader :connection, :migration_wrapper

        def find_or_create_next_batched_job(active_migration)
          batching_strategy = active_migration.batch_class.new(connection: connection)

          # Run the cursor-based batching strategy logic instead if this is cursor-based.
          if batching_strategy.is_a?(Gitlab::BackgroundMigration::BatchingStrategies::BaseCursorBatchingStrategy)
            if next_batch_range = find_next_cursor_batch_range(active_migration)
              (min_cursor, max_cursor) = next_batch_range
              active_migration.create_cursor_batched_job!(min_cursor, max_cursor)
            else
              active_migration.batched_jobs.retriable.first
            end
          elsif next_batch_range = find_next_batch_range(active_migration)
            active_migration.create_batched_job!(next_batch_range.min, next_batch_range.max)
          else
            active_migration.batched_jobs.retriable.first
          end
        end

        def find_next_batch_range(active_migration)
          batching_strategy = active_migration.batch_class.new(connection: connection)
          batch_min_value = active_migration.next_min_value

          next_batch_bounds = batching_strategy.next_batch(
            active_migration.table_name,
            active_migration.column_name,
            batch_min_value: batch_min_value,
            batch_size: active_migration.batch_size,
            job_arguments: active_migration.job_arguments,
            job_class: active_migration.job_class)

          return if next_batch_bounds.nil?

          clamped_batch_range(active_migration, next_batch_bounds)
        end

        def clamped_batch_range(active_migration, next_bounds)
          min_value, max_value = next_bounds

          return if min_value > active_migration.max_value

          max_value = max_value.clamp(min_value, active_migration.max_value)

          (min_value..max_value)
        end

        def find_next_cursor_batch_range(active_migration)
          batching_strategy = active_migration.batch_class.new(connection: connection)
          prev_batch_end_cursor = active_migration.prev_batch_ending_cursor

          next_batch_bounds = batching_strategy.next_cursor_batch_range(
            active_migration.table_name,
            prev_batch_end_cursor: prev_batch_end_cursor,
            batch_size: active_migration.batch_size,
            job_arguments: active_migration.job_arguments,
            job_class: active_migration.job_class
          )

          return if next_batch_bounds.nil?

          next_batch_bounds = next_batch_bounds.map do |cursor|
            cursor.merge(ordering_key: batching_strategy.ordering_key_for_cursor(cursor))
          end

          return if next_batch_bounds.nil?

          clamped_cursor_batch_range(active_migration, next_batch_bounds)
        end

        def clamped_cursor_batch_range(active_migration, next_bounds)
          min_batch_cursor, max_batch_cursor = next_bounds

          # TODO: this is saying no more batches if the max is >= the batch max.
          #  is this an off-by-one error if the entire last batch is just the last cursor?
          #  Should the cursors form half-open ranges so that we don't get crazy timestamp problems?
          return if smaller_cursor(min_batch_cursor, active_migration.max_cursor) == active_migration.max_cursor

          max_batch_cursor = smaller_cursor(max_batch_cursor, active_migration.max_cursor)

          [min_batch_cursor, max_batch_cursor]
        end

        def smaller_cursor(cursor_a, cursor_b)
          raise 'first cursor must have ordering key' unless cursor_a.key?('ordering_key')
          raise 'second cursor must have ordering key' unless cursor_b.key?('ordering_key')

          unless cursor_a['ordering_key'].length == cursor_b['ordering_key'].length
            raise 'probably a bug if different lengths'
          end

          # 1/9 vs 100/9
          cursor_a['ordering_key'] < cursor_b['ordering_key'] ? cursor_a : cursor_b
        end

        def finish_active_migration(active_migration)
          return if active_migration.batched_jobs.active.exists?

          if active_migration.batched_jobs.with_status(:failed).exists?
            active_migration.failure!
          else
            active_migration.finish!
          end
        end

        def run_migration_while(migration, status)
          while migration.status_name == status
            run_migration_job(migration)

            if migration.cursor_based?
              migration.reload_last_job_by_cursor
            else
              migration.reload_last_job
            end
          end
        end

        def adjust_migration(active_migration)
          signals = Gitlab::Database::HealthStatus.evaluate(active_migration.health_context)

          if signals.any?(&:stop?)
            active_migration.hold!
          else
            active_migration.optimize!
          end
        end
      end
    end
  end
end
