# frozen_string_literal: true

class ScheduleAsyncValidationOnVulnRepoInfoFindingFk < Gitlab::Database::Migration[2.3]
  DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = ['20251215165934']
  FK_NAME = :fk_23051d8007
  milestone '18.9'

  disable_ddl_transaction!

  def up
    prepare_async_foreign_key_validation :vulnerability_representation_information, :vulnerability_occurrence_id,
      name: FK_NAME
  end

  def down
    unprepare_async_foreign_key_validation :vulnerability_representation_information, :vulnerability_occurrence_id,
      name: FK_NAME
  end
end
