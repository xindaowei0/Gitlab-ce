# frozen_string_literal: true

class AddOrganizationIdToPartitionedCiRunnerMachines < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  milestone '17.11'

  disable_ddl_transaction!

  TABLE_NAME = 'ci_runner_machines'
  PARTITIONED_TABLE_NAME = 'ci_runner_machines_687967fa8a'
  CONSTRAINT_NAME = 'check_organization_id_nullness'

  def up
    with_lock_retries do
      add_column(TABLE_NAME, :organization_id, :bigint, if_not_exists: true)

      if partitioned_table_name != TABLE_NAME
        add_column(partitioned_table_name, :organization_id, :bigint, if_not_exists: true)
      end
    end

    add_check_constraint(
      "instance_type_#{partitioned_table_name}", 'organization_id IS NULL', CONSTRAINT_NAME, validate: false
    )
    %w[group_type project_type].each do |runner_type|
      add_check_constraint(
        "#{runner_type}_#{partitioned_table_name}", 'organization_id IS NOT NULL', CONSTRAINT_NAME, validate: false)
    end
  end

  def down
    %w[instance_type group_type project_type].each do |runner_type|
      remove_check_constraint("#{runner_type}_#{partitioned_table_name}", CONSTRAINT_NAME)
    end

    with_lock_retries do
      remove_column(partitioned_table_name, :organization_id, if_exists: true) if partitioned_table_name != TABLE_NAME
      remove_column(TABLE_NAME, :organization_id, if_exists: true)

      recreate_sync_trigger if table_exists?(PARTITIONED_TABLE_NAME)
    end
  end

  private

  # ci_runner_machines_687967fa8a was renamed to ci_runners in https://gitlab.com/gitlab-org/gitlab/-/merge_requests/182859
  # (17.10) as a post-deployment migration. This migration might end up being executed earlier than that migration in
  # self-managed environments.
  # Instead of waiting for a required stop in 17.11, we'll look at whether the source partitioned table is still there.
  # If it is, we'll add the column there, and the table will end up being renamed later.
  def partitioned_table_name
    @table_name ||= table_exists?(PARTITIONED_TABLE_NAME) ? PARTITIONED_TABLE_NAME : TABLE_NAME
  end

  def recreate_sync_trigger
    # Ensure organization_id state is reflected in the sync trigger
    drop_sync_trigger(TABLE_NAME)

    create_trigger_to_sync_tables(TABLE_NAME, target_table_name, %w[id])
  end
end
