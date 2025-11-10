# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::RunnerAdmissionControllerToken, feature_category: :continuous_integration do
  it { is_expected.to belong_to(:runner_admission_controller).class_name('Ci::RunnerAdmissionController') }

  describe 'validations' do
    subject { build(:ci_runner_admission_controller_token) }

    it { is_expected.to validate_length_of(:description).is_at_most(1024) }
    it { is_expected.to validate_presence_of(:token_digest) }
    it { is_expected.to validate_length_of(:token_digest).is_at_most(255) }
  end
end
