# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class BackfillPartitionedMergeRequestDiffCommits < CursorBatchedMigrationJob
      operation_name :update_all
      feature_category :code_review_workflow

      TARGET_TABLE = 'merge_request_diff_commits_b5377a7a34'

      def perform
        each_sub_batch do |relation|
          connection.execute(<<~SQL)
            INSERT INTO #{TARGET_TABLE} (
              authored_date,
              committed_date,
              sha,
              message,
              trailers,
              commit_author_id,
              committer_id,
              merge_request_diff_id,
              relative_order,
              project_id
            )
            SELECT
              mrdc.authored_date,
              mrdc.committed_date,
              mrdc.sha,
              mrdc.message,
              mrdc.trailers,
              mrdc.commit_author_id,
              mrdc.committer_id,
              mrdc.merge_request_diff_id,
              mrdc.relative_order,
              mrd.project_id
            FROM merge_request_diff_commits mrdc
            LEFT JOIN merge_request_diffs mrd
            ON mrd.id = mrdc.merge_request_diff_id
            WHERE (merge_request_diff_id, relative_order)
            IN (#{relation.select(:merge_request_diff_id, :relative_order).to_sql});
          SQL
        end
      end

      def base_relation
        model = define_batchable_model(batch_table, connection: connection)

        cursor_expression = Arel::Nodes::Grouping.new([model.arel_table[:merge_request_diff_id], model.arel_table[:relative_order]])

        cursor_gteq_start = cursor_expression.gteq(arel_for_cursor(start_cursor))
        cursor_lteq_end = cursor_expression.lteq(arel_for_cursor(end_cursor))

        where_condition = Arel::Nodes::And.new([cursor_gteq_start, cursor_lteq_end])

        model.where(where_condition)
      end

      def each_sub_batch
        model = define_batchable_model(batch_table, connection: connection, base_class: ApplicationRecord)

        scope = model.order(:merge_request_diff_id, :relative_order)

        scope, success = Gitlab::Pagination::Keyset::SimpleOrderBuilder.build(scope)
        order = Gitlab::Pagination::Keyset::Order.extract_keyset_order_object(scope)
        raise 'Failed to construct a keyset order' unless success

        Gitlab::Pagination::Keyset::Iterator.new(scope: base_relation.order(order))
                                            .each_batch(of: sub_batch_size) do |sub_batch|
          yield sub_batch
        end
      end

      private

      def arel_for_cursor(cursor)
        model = define_batchable_model(batch_table, connection: connection)
        Arel::Nodes::Grouping.new([
                                    Arel::Nodes.build_quoted(cursor['merge_request_diff_id'], model.arel_table[:merge_request_diff_id]),
                                    Arel::Nodes.build_quoted(cursor['relative_order'], model.arel_table[:relative_order])
                                  ])
      end
    end
  end
end
