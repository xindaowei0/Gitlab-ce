# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Status::Stage::PlayManual, feature_category: :continuous_integration do
  let(:stage) { double('stage') }
  let(:play_manual) { described_class.new(stage) }

  describe '#action_icon' do
    subject { play_manual.action_icon }

    it { is_expected.to eq('play') }
  end

  describe '#action_button_title' do
    subject { play_manual.action_button_title }

    it { is_expected.to eq('Run all manual') }
  end

  describe '#action_title' do
    subject { play_manual.action_title }

    it { is_expected.to eq('Run all manual') }
  end

  describe '#action_path' do
    let_it_be(:stage) { create(:ci_stage) }
    let_it_be(:build) { create(:ci_build, :manual, stage_id: stage.id) }
    let(:pipeline) { stage.pipeline }
    let(:play_manual) { stage.detailed_status(create(:user)) }

    subject { play_manual.action_path }

    it { is_expected.to eq("/#{pipeline.project.full_path}/-/pipelines/#{pipeline.id}/stages/#{stage.name}/play_manual") }
  end

  describe '#action_method' do
    subject { play_manual.action_method }

    it { is_expected.to eq(:post) }
  end

  describe '#confirmation_message' do
    let(:stage) { create(:ci_stage, status: 'manual') }
    let(:play_manual) { stage.detailed_status(create(:user)) }

    subject { play_manual.confirmation_message }

    context 'with manual build' do
      before do
        create(:ci_build, :manual, :with_manual_confirmation, stage_id: stage.id)
      end

      it 'outputs the expected message' do
        is_expected.to eq('This stage has one or more manual jobs that require ' \
                          'confirmation before retrying. Do you want to proceed?')
      end
    end

    context 'without manual build' do
      before do
        create(:ci_build, stage_id: stage.id)
      end

      it { is_expected.to be_nil }
    end
  end

  describe '.matches?' do
    let_it_be_with_reload(:stage) { create(:ci_stage) }

    let(:user) { double('user') }

    subject { described_class.matches?(stage, user) }

    context 'when build is skipped' do
      let_it_be(:build) { create(:ci_build, stage_id: stage.id, status: :skipped) }

      it { is_expected.to be_falsey }
    end

    context 'when build is manual' do
      let_it_be(:build) { create(:ci_build, :manual, stage_id: stage.id) }

      it { is_expected.to be_truthy }
    end

    context 'when build is scheduled' do
      let_it_be(:build) { create(:ci_build, :scheduled, stage_id: stage.id) }

      it { is_expected.to be_truthy }
    end

    context 'when build is success' do
      let_it_be(:build) { create(:ci_build, stage_id: stage.id, status: :success) }

      context 'and does not have manual builds' do
        it { is_expected.to be_falsy }
      end
    end
  end
end
