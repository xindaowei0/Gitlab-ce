# frozen_string_literal: true

class TruncateCiRunnerMachinesArchivedTable < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    # The ci_runner_machines_archived might be out of sync with ci_runner_machines,
    # causing inserts into ci_runner_machines to fail with a foreign key constraint.
    # To avoid errors in the future, and given that this data is not required,
    # let's truncate the table.
    truncate_tables!('ci_runner_machines_archived') if table_exists?(:ci_runner_machines_archived)
  end

  def down
    # no-op
  end
end
