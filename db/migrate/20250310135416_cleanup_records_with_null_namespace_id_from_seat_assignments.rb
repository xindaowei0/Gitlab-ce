# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CleanupRecordsWithNullNamespaceIdFromSeatAssignments < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.10'

  BATCH_SIZE = 1000

  class SeatAssignment < MigrationRecord
    include EachBatch

    self.table_name = 'subscription_seat_assignments'
  end

  def up
    # no-op - this migration is required to allow a rollback of `ChangeSeatAssignmentNamespaceIdOptional`
  end

  def down
    SeatAssignment.each_batch(of: BATCH_SIZE) do |relation|
      relation
        .where(namespace_id: nil)
        .delete_all
    end
  end
end
