# frozen_string_literal: true

class BackfillMergeRequestLatestMergeRequestDiffIdBigint < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.11'

  TABLE = :merge_requests
  COLUMN = :latest_merge_request_diff_id

  def up
    backfill_conversion_of_integer_to_bigint(TABLE, COLUMN)
  end

  def down
    revert_backfill_conversion_of_integer_to_bigint(TABLE, COLUMN)
  end
end
