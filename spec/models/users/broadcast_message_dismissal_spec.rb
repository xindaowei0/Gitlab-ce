# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::BroadcastMessageDismissal, feature_category: :onboarding do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:broadcast_message) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:user) }
    it { is_expected.to validate_presence_of(:broadcast_message) }
  end
end
