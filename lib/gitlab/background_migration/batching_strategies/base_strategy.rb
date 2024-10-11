# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    module BatchingStrategies
      # Simple base class for batching strategy job classes.
      #
      # Any strategy class that inherits from the base class will have connection to the tracking database set on
      # initialization.
      class BaseStrategy
        def initialize(connection:)
          @connection = connection
        end

        def next_batch(*arguments)
          raise NotImplementedError,
            "#{self.class} does not implement #{__method__}"
        end

        def split_job!(job)
          new_batch_size = job.batch_size / 2

          return job.update!(attempts: 0) if new_batch_size < 1

          next_batch_bounds = next_batch(
            job.batched_migration.table_name,
            job.batched_migration.column_name,
            batch_min_value: job.min_value,
            batch_size: new_batch_size,
            job_arguments: job.batched_migration.job_arguments,
            job_class: job.batched_migration.job_class
          )

          midpoint = next_batch_bounds.last

          # We don't want the midpoint to go over the existing max_value because
          # those IDs would already be in the next batched migration job.
          # This could happen when a lot of records in the current batch are deleted.
          #
          # In this case, we just lower the batch size so that future calls to this
          # method could eventually split the job if it continues to fail.
          if midpoint >= job.max_value
            job.update!(batch_size: new_batch_size, attempts: 0)
          else
            old_max_value = job.max_value

            job.update!(
              batch_size: new_batch_size,
              max_value: midpoint,
              attempts: 0,
              started_at: nil,
              finished_at: nil,
              metrics: {}
            )

            new_record = job.dup
            new_record.min_value = midpoint + 1
            new_record.max_value = old_max_value
            new_record.save!
          end
        end

        private

        attr_reader :connection
      end
    end
  end
end
