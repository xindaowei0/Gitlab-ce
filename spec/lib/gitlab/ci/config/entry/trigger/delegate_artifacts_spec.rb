# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::Trigger::DelegateArtifacts do
  subject(:entry) { described_class.new(config) }

  context 'when entry config is correct' do
    context 'when the config is true' do
      let(:config) { true }

      it 'returns set values' do
        expect(entry.value).to eq(true)
      end

      it { is_expected.to be_valid }
    end

    context 'when the config is false' do
      let(:config) { false }

      it 'returns set values' do
        expect(entry.value).to eq(true)
      end

      it { is_expected.to be_valid }
    end

    context 'when the config is a string array' do
      let(:config) { %w[job-1 job-2] }

      it 'returns set values' do
        expect(entry.value).to match_array(config)
      end

      it { is_expected.to be_valid }
    end
  end

  context 'when entry value is not correct' do
    context 'invalid attribute' do
      let(:config) do
        {
          xxx_variables: true
        }
      end

      it { is_expected.not_to be_valid }

      it 'reports error' do
        expect(entry.errors).to include 'config must be either boolean or list of strings'
      end
    end

    context 'non-boolean value' do
      let(:config) do
        {
          yaml_variables: 'okay'
        }
      end

      it { is_expected.not_to be_valid }

      it 'reports error' do
        expect(entry.errors).to include 'config must be either boolean or list of strings'
      end
    end
  end
end
