# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe QueueCorrectClosedMergeRequests, migration: :gitlab_?, feature_category: :code_review_workflow do
  let!(:batched_migration) { described_class::MIGRATION }

  describe "on gitlab.com", :saas do
    it 'schedules a new batched migration' do
      reversible_migration do |migration|
        migration.before -> {
          expect(batched_migration).not_to have_scheduled_batched_migration
        }

        migration.after -> {
          expect(batched_migration).to have_scheduled_batched_migration(
            gitlab_schema: :gitlab_main,
            table_name: :merge_requests,
            column_name: :merge_status,
            interval: described_class::DELAY_INTERVAL,
            batch_size: described_class::BATCH_SIZE,
            sub_batch_size: described_class::SUB_BATCH_SIZE
          )
        }
      end
    end

    # describe 'not on gitlab.com' do
    #   it 'does nothing when not on gitlab.com' do
    #     expect(migration).not_to receive(:remove_concurrent_index_by_name)
    #
    #     migration.up
    #   end
    #
    #   # it 'removes the index when on gitlab.com', :saas do
    #   #   expect(migration).to receive(:remove_concurrent_index_by_name)
    #   #
    #   #   migration.up
    #   # end
    # end
  end
end
