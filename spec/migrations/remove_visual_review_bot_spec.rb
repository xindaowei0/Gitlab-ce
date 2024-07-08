# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe RemoveVisualReviewBot, migration: :gitlab_main, feature_category: :user_profile do
  let(:migration) { described_class.new }

  let(:users_table) { table(:users) }
  let(:namespaces_table) { table(:namespaces) }
  let(:achievements_table) { table(:achievements) }
  let(:user_achievements_table) { table(:user_achievements) }
  let(:namespace) { namespaces_table.create!(name: 'something', path: generate(:username)) }
  let(:achievement) { achievements_table.create!(name: 'something', namespace_id: namespace.id) }
  let(:visual_review_bot_user) do
    users_table.create!(username: generate(:username), email: 'visualreviewbot@example.com', projects_limit: 0,
      user_type: 3)
  end

  let(:ghost_user) do
    users_table.create!(username: generate(:username), email: 'ghost@example.com', projects_limit: 0, user_type: 5)
  end

  let(:awarding_user) do
    users_table.create!(username: generate(:username), email: generate(:email), projects_limit: 0)
  end

  let!(:user_achievement) do
    user_achievements_table.create!(user_id: visual_review_bot_user.id, achievement_id: achievement.id,
      awarded_by_user_id: visual_review_bot_user.id)
  end

  describe '#up' do
    context 'when ghost user exists' do
      it 'does not raise an error' do
        expect { migrate! }.not_to raise_error
      end
    end
  end
end
