# frozen_string_literal: true

class InitConversionForMergeRequestsLatestMergeRequestDiffIdBigint < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  TABLE = :merge_requests
  COLUMN = :latest_merge_request_diff_id

  def up
    initialize_conversion_of_integer_to_bigint(TABLE, COLUMN)
  end

  def down
    revert_initialize_conversion_of_integer_to_bigint(TABLE, COLUMN)
  end
end
