# frozen_string_literal: true

class CreatePartitionsForCiRunnerTags < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  milestone '17.6'

  def change
    create_list_partitions(
      'ci_runner_tags',
      { instance_type: 1, group_type: 2, project_type: 3 },
      '%{partition_name}_%{table_name}')
  end
end
