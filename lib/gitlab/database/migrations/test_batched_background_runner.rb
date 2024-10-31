# frozen_string_literal: true

module Gitlab
  module Database
    module Migrations
      class TestBatchedBackgroundRunner < BaseBackgroundRunner
        include Gitlab::Database::DynamicModelHelpers

        MIGRATION_DETAILS_FILE_NAME = 'details.json'

        def initialize(result_dir:, connection:, from_id:)
          super(result_dir: result_dir, connection: connection)
          @connection = connection
          @from_id = from_id
        end

        def jobs_by_migration_name
          set_shared_model_connection do
            Gitlab::Database::BackgroundMigration::BatchedMigration
              .executable
              .where('id > ?', from_id)
              .to_h do |migration|
              batching_strategy = migration.batch_class.new(connection: connection)

              is_cursor = migration.cursor_based?

              # Dark voodoo begins here, we are going to pretend every migration is a cursor migration and unwrap the
              # curosr if it is not
              cursor_columns = is_cursor ? migration.job_class.cursor_columns : [migration.column_name]

              # Dark voodoo continues, we wrap the single result into an array (that we pretend is a cursor) if this
              # is not a cursor migration. (next_min_value has an if check on cursor? and returns either array or int)
              table_min_cursor = Array.wrap(migration.next_min_value)


              ordering = cursor_columns.map { |c| { c => :desc } }

              rows_ordered_backwards = define_batchable_model(migration.table_name, connection: connection)
                                        .order(*ordering)
              # If only one column, pluck.first returns a single value for that column instead of an array of all (1) column(s)
              # So wrap the result for consistency with
              table_max_cursor = Array.wrap(rows_ordered_backwards.limit(1).pluck(*cursor_columns).first)

              largest_batch_start = rows_ordered_backwards.offset(migration.batch_size).limit(1).pluck(*cursor_columns).first

              # variance is the portion of the batch range that we shrink between variance * 0 and variance * 1
              # to pick actual batches to sample.

              # Here we're going to do something that is explicitly WRONG, but good enough - we assume that we can
              # just scale the first element of the cursor to get a reasonable percentage of the way through the table.
              # This is really not true at all, but it's close enough for testing.
              # For the rest of our example cursors, we'll just use the rest of the min cursor
              variance = table_max_cursor[0] - table_min_cursor[0]

              batch_starts = uniform_fractions
                               .lazy # frac varies from 0 to 1, values in smallest_batch_start..largest_batch_start
                               .map do |frac|
                cursor = table_min_cursor.dup
                cursor[0] += (variance * frac).to_i
                cursor
              end

              # Track previously run batches so that we stop sampling if a new batch would intersect an older one
              # TODO: Better document that this is an array of ranges where the range edges are cursors (which are arrays)
              # And this works because Range#cover? works if the range parts implement <=> and
              # Array implements <=> lexicographically
              completed_batches = []

              jobs_to_sample = batch_starts
                                 # Stop sampling if a batch would intersect a previous batch
                                 .take_while { |start| completed_batches.none? { |batch| batch.cover?(start) } }
                                 .map do |batch_start|
                # The current block is lazily evaluated as part of the jobs_to_sample enumerable
                # so it executes after the enclosing using_connection block has already executed
                # Therefore we need to re-associate with the explicit connection again
                Gitlab::Database::SharedModel.using_connection(connection) do
                  next_bounds = batching_strategy.next_batch(
                    migration.table_name,
                    migration.column_name,
                    batch_min_value: is_cursor ? batch_start : batch_start[0],
                    batch_size: migration.batch_size,
                    job_class: migration.job_class,
                    job_arguments: migration.job_arguments
                  )

                  # If no rows match, the next_bounds are nil.
                  # This will only happen if there are zero rows to match from the current sampling point to the end
                  # of the table
                  # Simulate the approach in the actual background migration worker by not sampling a batch
                  # from this range.
                  # (The actual worker would finish the migration, but we may find batches that can be sampled elsewhere
                  # in the table)
                  if next_bounds.nil?
                    # If the migration has no work to do across the entire table, sampling can get stuck
                    # in a loop if we don't mark the attempted batches as completed
                    # We need to guess a size for this. The batch size of the migration is way too big in all
                    # cases with a 2-element or more cursor, but it doesn't really matter so we just guess that.
                    synthetic_cursor_offset = migration.batch_size
                    batch_end = batch_start.dup
                    batch_end[0] += synthetic_cursor_offset
                    completed_batches << (batch_start..batch_end)
                    next
                  end

                  batch_min, batch_max = next_bounds

                  job = migration.create_batched_job!(batch_min, batch_max)

                  if is_cursor
                    completed_batches << (batch_min..batch_max)
                  else
                    completed_batches << ([batch_min]..[batch_max])
                  end

                  job
                end
              end.reject(&:nil?) # Remove skipped batches from the lazy list of batches to test

              job_class_name = migration.job_class_name

              export_migration_details(job_class_name, migration.slice(:interval, :total_tuple_count, :max_batch_size))

              [job_class_name, jobs_to_sample]
            end
          end
        end

        def run_job(job)
          set_shared_model_connection do
            Gitlab::Database::BackgroundMigration::BatchedMigrationWrapper.new(connection: connection).perform(job)
          end
        end

        def uniform_fractions
          Enumerator.new do |y|
            # Generates equally distributed fractions between 0 and 1, with increasing detail as more are pulled from
            # the enumerator.
            # 0, 1 (special case)
            # 1/2
            # 1/4, 3/4
            # 1/8, 3/8, 5/8, 7/8
            # etc.
            # The pattern here is at each outer loop, the denominator multiplies by 2, and at each inner loop,
            # the numerator counts up all odd numbers 1 <= n < denominator.
            y << 0
            y << 1

            # denominators are each increasing power of 2
            denominators = (1..).lazy.map { |exponent| 2**exponent }

            denominators.each do |denominator|
              # Numerators at the current step are all odd numbers between 1 and the denominator
              numerators = (1..denominator).step(2)

              numerators.each do |numerator|
                next_frac = numerator.fdiv(denominator)
                y << next_frac
              end
            end
          end
        end

        private

        attr_reader :from_id

        def set_shared_model_connection(&block)
          Gitlab::Database::SharedModel.using_connection(connection, &block)
        end

        def job_meta(job)
          set_shared_model_connection do
            job.slice(:min_value, :max_value, :batch_size, :sub_batch_size, :pause_ms)
          end
        end

        def export_migration_details(migration_name, attributes)
          directory = result_dir.join(migration_name)

          FileUtils.mkdir_p(directory) unless Dir.exist?(directory)

          File.write(directory.join(MIGRATION_DETAILS_FILE_NAME), attributes.to_json)
        end

        def observers
          ::Gitlab::Database::Migrations::Observers.all_observers + [
            ::Gitlab::Database::Migrations::Observers::BatchDetails
          ]
        end

      end
    end
  end
end
