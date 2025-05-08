# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe QueueBackfillWorkItemsStatusData, migration: :gitlab_main, feature_category: :team_planning do
  let!(:batched_migration) { described_class::MIGRATION }

  it 'schedules a new batched migration' do
    reversible_migration do |migration|
      migration.before -> {
        expect(batched_migration).not_to have_scheduled_batched_migration
      }

      migration.after -> {
        expect(batched_migration).to have_scheduled_batched_migration(
          gitlab_schema: :gitlab_main,
          table_name: :issues,
          column_name: :id,
          batch_size: described_class::BATCH_SIZE,
          sub_batch_size: described_class::SUB_BATCH_SIZE
        )
      }
    end
  end

  it 'correctly removes the migration when rolling back' do
    migration = described_class.new

    Gitlab::Database::BackgroundMigration::BatchedMigration.create!(
      job_class_name: batched_migration,
      table_name: :issues,
      column_name: :id,
      job_arguments: [],
      interval: 2.minutes,
      min_value: 1,
      max_value: 5,
      batch_size: described_class::BATCH_SIZE,
      sub_batch_size: described_class::SUB_BATCH_SIZE,
      gitlab_schema: :gitlab_main,
      status: :pending
    )

    expect { migration.down }.to change { Gitlab::Database::BackgroundMigration::BatchedMigration.count }.by(-1)
  end
end
