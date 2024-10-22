# frozen_string_literal: true

class InitializeBigintConversionForCiTriggerRequests < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  TABLE = :ci_trigger_requests
  COLUMNS = %i[id trigger_id commit_id]

  def up
    initialize_conversion_of_integer_to_bigint(TABLE, COLUMNS)
  end

  def down
    revert_initialize_conversion_of_integer_to_bigint(TABLE, COLUMNS)
  end
end
