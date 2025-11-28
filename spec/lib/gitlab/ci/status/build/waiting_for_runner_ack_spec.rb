# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Status::Build::WaitingForRunnerAck, feature_category: :continuous_integration do
  let_it_be(:user, freeze: true) { create(:user) }
  let_it_be(:project, freeze: true) { create(:project) }

  let(:status) { instance_double(Gitlab::Ci::Status::Core) }

  let(:instance) do
    described_class.new(status)
  end

  describe '#illustration' do
    subject(:illustration) { instance.illustration }

    it { is_expected.to include(:image, :size, :title, :content) }
  end

  describe '.matches?' do
    subject { described_class.matches?(build, user) }

    context 'when build is waiting for runner acknowledgment' do
      let(:build) { create(:ci_build, :waiting_for_runner_ack, project: project) }

      it 'is a correct match' do
        is_expected.to be true
      end
    end

    context 'when build is not waiting for runner acknowledgment' do
      let(:build) { create(:ci_build, :pending, project: project) }

      it 'does not match' do
        is_expected.to be false
      end
    end

    context 'when build is queued' do
      let(:build) { create(:ci_build, :pending, :queued, project: project) }

      it 'does not match' do
        is_expected.to be false
      end
    end

    context 'when build is running' do
      let(:build) { create(:ci_build, :running, project: project) }

      it 'does not match' do
        is_expected.to be false
      end
    end
  end
end
