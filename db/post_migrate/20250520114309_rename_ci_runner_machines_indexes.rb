# frozen_string_literal: true

class RenameCiRunnerMachinesIndexes < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  TABLE_NAME = 'ci_runner_machines'

  INDEXES = [
    %w[index_ci_runner_machines_on_major_version_trigram index_ci_runner_machines_on_major_version],
    %w[index_ci_runner_machines_on_minor_version_trigram index_ci_runner_machines_on_minor_version],
    %w[index_ci_runner_machines_on_patch_version_trigram index_ci_runner_machines_on_patch_version]
  ]

  def up
    INDEXES.each do |old_name, new_name|
      rename_index(TABLE_NAME, old_name, new_name)
    end
  end

  def down
    INDEXES.each do |new_name, old_name|
      rename_index(TABLE_NAME, old_name, new_name)
    end
  end
end
