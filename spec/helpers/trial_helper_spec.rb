# frozen_string_literal: true

require 'spec_helper'

RSpec.describe TrialHelper, feature_category: :team_planning do
  describe '#new_trial_url' do
    let!(:current_user) { build(:user) }

    it "return the trial url" do
      email = Base64.strict_encode64(current_user.email)
      expected_url = "https://customers.staging.gitlab.com/trials/new?return_to=http%3A%2F%2Flocalhost&id=#{email}"
      expect(new_trial_url).to eq(expected_url)
    end
  end
end
