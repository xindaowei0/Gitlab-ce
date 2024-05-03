# frozen_string_literal: true

module Gitlab
  module Ci
    module Components
      module Usages
        # Iterates through the target scope in batches. For each target ID, aggregates the component
        # usage count in batches for the given window. Maintains a Redis cursor so that the counter
        # can resume from where it left off on each run. We collect the count in Rails because the
        # SQL query `COUNT(DISTINCT(*))` is not performant when the dataset is large. This service
        # should be run with an exclusive lease for each unique `cursor_redis_key`.
        #
        # target_scope:
        #   - ActiveRecord relation from which to retrieve the target IDs.
        #   - Processed in order of ID ascending. The target model should have `include EachBatch`.
        #
        # group_by_column:
        #   - Column name in the usage table (foreign key of the target.)
        #
        # each_batch:
        #   - Yields each batch of `usage_counts` to the block.
        #   - `usage_counts` format: { target_object1 => 100, target_object2 => 200, ... }
        #   - Returns a Result containing the `cursor` object and `total_targets_completed`.
        #
        # rubocop: disable CodeReuse/ActiveRecord -- Custom queries required for data processing
        class Aggregator
          include Gitlab::Utils::StrongMemoize

          Result = Struct.new(:cursor, :total_targets_completed, keyword_init: true)

          TARGET_BATCH_SIZE = 1000
          DISTINCT_USAGE_BATCH_SIZE = 100
          MAX_RUNTIME = 4.minutes # Should be >= scheduling frequency so there is no gap between job runs

          CURSOR_TYPES = {
            rolling_window: Aggregators::Cursors::RollingWindow
          }.freeze

          def initialize(target_scope:, group_by_column:, cursor_type:, cursor_redis_key:)
            @target_scope = target_scope
            @group_by_column = group_by_column
            @cursor_type = cursor_type
            @cursor_redis_key = cursor_redis_key
          end

          def each_batch(&usage_counts_block)
            @runtime_limiter = Gitlab::Metrics::RuntimeLimiter.new(MAX_RUNTIME)
            @cursor = CURSOR_TYPES[cursor_type].new(cursor_redis_key, target_scope: target_scope)

            total_targets_completed = process_targets(&usage_counts_block)

            Result.new(cursor: cursor, total_targets_completed: total_targets_completed)
          end

          private

          attr_reader :target_scope, :group_by_column, :cursor_type, :cursor_redis_key, :runtime_limiter, :cursor

          def process_targets
            return 0 unless cursor.data_ready?

            total_targets_completed = 0
            restored_target_scope = target_scope.where('id >= ?', cursor.target_id)

            restored_target_scope.each_batch(of: TARGET_BATCH_SIZE) do |targets_relation|
              usage_counts = aggregate_usage_counts(targets_relation)

              yield usage_counts if usage_counts.present?

              total_targets_completed += usage_counts.length
              break if runtime_limiter.over_time?
            end

            # Only advance the cursor if we're not in the middle of a count
            cursor.advance unless cursor.changed? && cursor.last_usage_count > 0
            cursor.save!

            total_targets_completed
          end

          def aggregate_usage_counts(targets_relation)
            usage_counts = {}

            targets_relation.order(:id).each do |target|
              cursor.target_id = target.id

              usage_scope = ::Ci::Catalog::Resources::Components::Usage
                              .where(group_by_column => cursor.target_id)
                              .where(used_date: cursor.window.start_date..cursor.window.end_date)

              restored_usage_scope = usage_scope.where('used_by_project_id > ?', cursor.last_used_by_project_id)
              usage_counts[target] = cursor.last_usage_count

              restored_usage_scope
                .distinct_each_batch(column: :used_by_project_id, of: DISTINCT_USAGE_BATCH_SIZE) do |usages_relation|
                count = usages_relation.count
                usage_counts[target] += count

                if runtime_limiter.over_time? && count == DISTINCT_USAGE_BATCH_SIZE
                  cursor.last_used_by_project_id = usages_relation.maximum(:used_by_project_id).to_i
                  cursor.last_usage_count = usage_counts[target]

                  usage_counts.delete(target) # Remove the incomplete count
                  break
                end
              end

              break if runtime_limiter.over_time?
            end

            usage_counts
          end
        end
        # rubocop: enable CodeReuse/ActiveRecord
      end
    end
  end
end
