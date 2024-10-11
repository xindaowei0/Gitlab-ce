# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    module BatchingStrategies
      # Base class for batching strategy jobs that depend on cursor-based batching
      class BaseCursorBatchingStrategy
        attr_reader :connection

        def initialize(connection:)
          @connection = connection
        end

        # Must return an array of [min_cursor, max_cursor]
        def next_cursor_batch_range(table_name, prev_batch_end_cursor:, batch_size:, job_arguments:, job_class:)
          raise NotImplementedError,
            "#{self.class} does not implement #{__method__}"
        end

        def split_job!(job)
          # Reset attempts and retry if job cannot be split any further
          return job.update!(attempts: 0) if job.batch_size == 1

          new_batch_size = job.batch_size / 2

          next_batch_bounds = next_cursor_batch_range(
            job.batched_migration.table_name,
            prev_batch_end_cursor: job.min_cursor,
            batch_size: new_batch_size - 1,
            job_arguments: job.batched_migration.job_arguments,
            job_class: job.batched_migration.job_class
          )

          original_max_cursor = job.max_cursor

          job.update!(
            batch_size: new_batch_size,
            max_cursor: next_batch_bounds.last,
            attempts: 0,
            finished_at: nil,
            started_at: nil,
            metrics: {}
          )

          new_batch_bounds = next_cursor_batch_range(
            job.batched_migration.table_name,
            prev_batch_end_cursor: job.max_cursor,
            batch_size: 1,
            job_arguments: job.batched_migration.job_arguments,
            job_class: job.batched_migration.job_class
          )

          new_record = job.dup
          new_record.min_cursor = new_batch_bounds.first
          new_record.max_cursor = original_max_cursor
          new_record.save!
        end
      end
    end
  end
end
