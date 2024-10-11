# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    module BatchingStrategies
      class MergeRequestDiffBatchingStrategy < BaseCursorBatchingStrategy
        include Gitlab::Database::DynamicModelHelpers

        def next_cursor_batch_range(table_name, prev_batch_end_cursor:, batch_size:, job_arguments:, job_class:) # rubocop:disable Lint/UnusedMethodArgument -- method signature needs to be maintained
          model = define_batchable_model(table_name, connection: connection, base_class: ApplicationRecord)
          scope = model.order(:merge_request_diff_id, :relative_order)

          scope, success = Gitlab::Pagination::Keyset::SimpleOrderBuilder.build(scope)
          raise 'Failed to construct a keyset order' unless success

          order = Gitlab::Pagination::Keyset::Order.extract_keyset_order_object(scope)

          cursor_bounds = nil

          Gitlab::Pagination::Keyset::Iterator.new( # rubocop:disable Lint/UnreachableLoop -- pulling one batch out
            scope: model.order(order),
            cursor: prev_batch_end_cursor.columns
          ).each_batch(of: batch_size) do |batch|
            first_record = batch.first
            last_record = batch.last

            # If for some reason the batch is empty, skip
            break unless first_record && last_record

            first_cursor = order.cursor_attributes_for_node(first_record).transform_values(&:to_i)
            last_cursor = order.cursor_attributes_for_node(last_record).transform_values(&:to_i)
            cursor_bounds = [Gitlab::Database::Cursor.new(first_cursor), Gitlab::Database::Cursor.new(last_cursor)]
            break
          end

          cursor_bounds
        end
      end
    end
  end
end
