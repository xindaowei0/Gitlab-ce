# frozen_string_literal: true

# See http://doc.gitlab.com/ce/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class SchedulePopulateMergeRequestAssigneesTable < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false
  BATCH_SIZE = 10_000
  MIGRATION = 'PopulateMergeRequestAssigneesTable'

  disable_ddl_transaction!

  def up
    say 'Scheduling `PopulateMergeRequestAssigneesTable` jobs'
    # It will update around 4_500_000 records in batches of 10_000 merge
    # requests (running between 8 minutes) and should take around 60 hours to complete.
    #
    MergeRequest.all.each_batch(of: BATCH_SIZE) do |relation, index|
      range = relation.pluck('MIN(id)', 'MAX(id)').first

      BackgroundMigrationWorker.perform_in(index * 8.minutes, MIGRATION, range)
    end
  end
end
