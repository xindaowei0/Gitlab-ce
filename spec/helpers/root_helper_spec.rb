# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RootHelper, feature_category: :onboarding do
  let_it_be(:current_user) { build(:user) }

  describe '#homepage_app_data' do
    let_it_be(:review_requested_link) { "/dashboard/merge_requests?reviewer_username=#{current_user.username}" }
    let_it_be(:assigned_to_you_link) { "/dashboard/merge_requests?assignee_username=#{current_user.username}" }

    it 'returns the correct data' do
      expect(helper.homepage_app_data(current_user)).to eq({
        review_requested_link: review_requested_link,
        assigned_to_you_link: assigned_to_you_link
      })
    end
  end
end
