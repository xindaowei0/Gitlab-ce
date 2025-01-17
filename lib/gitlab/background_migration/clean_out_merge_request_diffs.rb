# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

module Gitlab
  module BackgroundMigration
    class CleanOutMergeRequestDiffs < BatchedMigrationJob
      # module Issuable
      #   ...
      #   STATE_ID_MAP = {
      #     opened: 1,
      #     closed: 2,
      #     merged: 3,
      #     locked: 4
      #   }.with_indifferent_access.freeze

      MERGED_STATE_ID = 3

      operation_name :CleanOutMergeRequestDiffs # This is used as the key on collecting metrics
      scope_to ->(relation) { relation.where(state_id: MERGED_STATE_ID) }
      feature_category :code_review_workflow

      def perform
        each_sub_batch do |sub_batch|
          subquery = sub_batch.where(squash: false).select(:id, :latest_merge_request_diff_id)

          connection.execute(
            <<~SQL
              WITH subquery_cte (merge_request_id, latest_merge_request_diff_id) AS MATERIALIZED (#{subquery.to_sql})
              DELETE FROM merge_request_diffs USING subquery_cte
              WHERE merge_request_diffs.merge_request_id = subquery_cte.merge_request_id
                AND merge_request_diffs.id <> subquery_cte.latest_merge_request_diff_id
            SQL
          )
        end
      end
    end
  end
end
