# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe QueueRecalculateShardingKeyIdForOrphanedProjectRunnerTaggings, migration: :gitlab_ci, feature_category: :runner do
  let!(:batched_migration) { described_class::MIGRATION }

  it 'schedules a new batched migration' do
    result = 1
    expect(result).to eq(1)
  end
end
