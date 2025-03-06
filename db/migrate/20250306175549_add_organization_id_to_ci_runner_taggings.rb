# frozen_string_literal: true

class AddOrganizationIdToCiRunnerTaggings < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::IndexHelpers

  milestone '17.10'

  disable_ddl_transaction!

  TABLE_NAME = 'ci_runner_taggings'
  CONSTRAINT_NAME = 'check_organization_id_nullness'

  def up
    with_lock_retries do
      add_column TABLE_NAME, :organization_id, :bigint, if_not_exists: true
    end

    add_check_constraint("#{TABLE_NAME}_instance_type", 'organization_id IS NULL', CONSTRAINT_NAME, validate: false)
    %w[group_type project_type].each do |runner_type|
      add_check_constraint(
        "#{TABLE_NAME}_#{runner_type}", 'organization_id IS NOT NULL', CONSTRAINT_NAME, validate: false)
    end

    add_concurrent_partitioned_index(
      TABLE_NAME, :organization_id, name: "index_#{TABLE_NAME}_on_organization_id_when_not_null")
  end

  def down
    remove_check_constraint(:ci_runner_taggings_instance_type, CONSTRAINT_NAME)
    remove_check_constraint(:ci_runner_taggings_group_type, CONSTRAINT_NAME)
    remove_check_constraint(:ci_runner_taggings_project_type, CONSTRAINT_NAME)

    with_lock_retries do
      remove_column TABLE_NAME, :organization_id, if_exists: true
    end
  end
end
