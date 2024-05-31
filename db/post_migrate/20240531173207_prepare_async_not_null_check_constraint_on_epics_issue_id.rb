# frozen_string_literal: true

class PrepareAsyncNotNullCheckConstraintOnEpicsIssueId < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  CONSTRAINT_NAME = 'check_450724d1bb'

  def up
    prepare_async_check_constraint_validation :epics, name: CONSTRAINT_NAME
  end

  def down
    unprepare_async_check_constraint_validation :epics, name: CONSTRAINT_NAME
  end
end
