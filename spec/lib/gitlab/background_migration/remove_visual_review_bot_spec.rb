# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::RemoveVisualReviewBot,
  feature_category: :user_profile,
  migration: :gitlab_main do
  let!(:ghost_user) do
    table(:users).create!(username: generate(:username), email: 'ghost@example.com', projects_limit: 0, user_type: 5)
  end

  let!(:visual_review_bot_user) do
    table(:users).create!(username: generate(:username), email: 'visualreviewbot@example.com', projects_limit: 0,
      user_type: 3)
  end

  let!(:user_achievement) do
    table(:user_achievements).create!(user_id: visual_review_bot_user.id, achievement_id: achievement.id,
      awarded_by_user_id: visual_review_bot_user.id)
  end

  subject(:migration) do
    described_class.new(
      start_id: 1,
      end_id: 5,
      batch_table: :users,
      batch_column: :id,
      sub_batch_size: 100,
      pause_ms: 0
    )
  end

  describe '#perform' do
    before do
      allow(Gitlab::BackgroundMigration::RemoveVisualReviewBot::UserAchievement)
        .to receive_message_chain(:where, :update_all)
        .and_return([])
    end

    it 'updates user achievements and deletes ghost_user' do
      migration.perform

      expect(user_achievement.reload.awarded_by_user_id).to eq(ghost_user.id)
      expect { visual_review_bot_user.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
