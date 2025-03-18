# frozen_string_literal: true

class IndexCiRunnerMachinesOnOrganizationId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::IndexHelpers

  milestone '17.11'

  disable_ddl_transaction!

  TABLE_NAME = 'ci_runner_machines'
  INDEX_NAME = "index_#{TABLE_NAME}_on_organization_id_when_not_null"

  def up
    add_concurrent_partitioned_index(
      TABLE_NAME, :organization_id, where: 'organization_id IS NOT NULL',
      name: INDEX_NAME)
  end

  def down
    remove_concurrent_partitioned_index_by_name(TABLE_NAME, INDEX_NAME)
  end
end
