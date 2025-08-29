# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe DeleteOrphanedCiRunnerTaggings, migration: :gitlab_ci, feature_category: :runner do
  describe '#up' do
    let(:runners) { table(:ci_runners, database: :ci, primary_key: :id) }
    let(:runner_taggings) { table(:ci_runner_taggings, database: :ci, primary_key: :id) }
    let(:tags) { table(:tags, database: :ci, primary_key: :id) }
    let!(:runner1) { runners.create!(runner_type: 1) }
    let!(:tag1) { tags.create!(name: 'Tag1', taggings_count: 1) }
    let!(:tagging1) do
      runner_taggings.create!(tag_id: tag1.id, runner_id: runner1.id, runner_type: runner1.runner_type)
    end

    let!(:tagging2) do
      runner_taggings.create!(tag_id: non_existing_record_id, runner_id: runner1.id, runner_type: runner1.runner_type)
    end

    it 'removes any orphaned runner taggings' do
      expect do
        migrate!
      end.to change { runner_taggings.count }.from(2).to(1)

      expect(runner_taggings.pluck(:id)).to contain_exactly(tagging1.id)
    end
  end
end
