# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::JobToken::AuthorizationLog, feature_category: :continuous_integration do
  describe 'Validations' do
    it { is_expected.to validate_presence_of(:project) }
    it { is_expected.to validate_presence_of(:build) }
    it { is_expected.to validate_presence_of(:user) }
    it { is_expected.to validate_presence_of(:ability) }
    it { is_expected.to validate_length_of(:ability).is_at_most(50) }
    it { is_expected.to validate_presence_of(:subject) }
    it { is_expected.to validate_length_of(:subject).is_at_most(50) }
  end

  describe 'Associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:project) }
    it { is_expected.to belong_to(:build) }
  end

  describe 'Scopes' do
  end
end
