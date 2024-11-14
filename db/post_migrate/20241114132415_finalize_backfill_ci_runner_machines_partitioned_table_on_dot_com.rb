# frozen_string_literal: true

class FinalizeBackfillCiRunnerMachinesPartitionedTableOnDotCom < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.6'

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  def up
    return unless Gitlab.com_except_jh?

    finalize_backfilling_partitioned_table :ci_runner_machines
  end

  def down
    # no op
  end
end
