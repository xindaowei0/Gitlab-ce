# frozen_string_literal: true

class BackfillCiTriggerRequestsForBigintConversion < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  TABLE = :ci_trigger_requests
  COLUMNS = %i[id trigger_id commit_id]

  def up
    backfill_conversion_of_integer_to_bigint(TABLE, COLUMNS)
  end

  def down
    revert_backfill_conversion_of_integer_to_bigint(TABLE, COLUMNS)
  end
end
