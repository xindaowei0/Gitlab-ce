# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillPartitionedMergeRequestDiffCommits < BatchedMigrationJob
      cursor :merge_request_diff_id, :relative_order
      operation_name :update_all
      feature_category :code_review_workflow

      # rubocop:disable Metrics/BlockLength -- raw SQL is more readable for this migration
      def perform
        each_sub_batch do |relation|
          connection.execute(<<~SQL)
            INSERT INTO merge_request_diff_commits_b5377a7a34 (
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
              source.authored_date,
              source.committed_date,
              source.sha,
              source.message,
              source.trailers,
              source.commit_author_id,
              source.committer_id,
              source.merge_request_diff_id,
              source.relative_order,
              mrd.project_id
            FROM merge_request_diff_commits source
            LEFT JOIN merge_request_diffs mrd ON mrd.id = source.merge_request_diff_id
            WHERE (merge_request_diff_id, relative_order) IN (#{relation.select(:merge_request_diff_id, :relative_order).to_sql})
            ON CONFLICT (merge_request_diff_id, relative_order) DO UPDATE SET project_id = excluded.project_id;
          SQL
        end
      end
      # rubocop:enable Metrics/BlockLength
    end
  end
end
