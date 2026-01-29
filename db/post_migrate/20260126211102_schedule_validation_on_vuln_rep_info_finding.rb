# frozen_string_literal: true

class ScheduleValidationOnVulnRepInfoFinding < Gitlab::Database::Migration[2.3]
  DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = ['20251215165934']
  CONSTRAINT_NAME = 'check_1eda3ef8fe'
  milestone '18.9'

  def up
    prepare_async_check_constraint_validation :vulnerability_representation_information, name: CONSTRAINT_NAME
  end

  def down
    unprepare_async_check_constraint_validation :vulnerability_representation_information, name: CONSTRAINT_NAME
  end
end
