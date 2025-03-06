# frozen_string_literal: true

class AddOrganizationIdToCiRunnerMachines < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  TABLE_NAME = 'ci_runner_machines'
  CONSTRAINT_NAME = 'check_organization_id_nullness'

  def up
    with_lock_retries do
      add_column TABLE_NAME, :organization_id, :bigint, if_not_exists: true
    end

    add_concurrent_index(TABLE_NAME, :organization_id, name: "index_#{TABLE_NAME}_on_organization_id_when_not_null")
  end

  def down
    with_lock_retries do
      remove_column TABLE_NAME, :organization_id, if_exists: true
    end
  end
end
