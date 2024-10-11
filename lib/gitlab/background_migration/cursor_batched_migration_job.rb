# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # rubocop:disable Metrics/ParameterLists -- Needs the same parameters as the parent class
    class CursorBatchedMigrationJob < BatchedMigrationJob
      attr_reader :start_cursor, :end_cursor

      def initialize(
        start_cursor:, end_cursor:, batch_table:, batch_column:, sub_batch_size:, pause_ms:,
        connection:, job_arguments: [], sub_batch_exception: nil
      )
        @start_cursor = start_cursor
        @end_cursor = end_cursor

        super(start_id: 0, end_id: 0, batch_table: batch_table, batch_column: batch_column,
              sub_batch_size: sub_batch_size, pause_ms: pause_ms, job_arguments: job_arguments,
              connection: connection, sub_batch_exception: sub_batch_exception)
      end

      def base_relation
        raise "Subclass must implement"
      end

      private

      def each_sub_batch(batching_arguments: nil, batching_scope: nil)
        super
      end
    end
    # rubocop:enable Metrics/ParameterLists
  end
end
