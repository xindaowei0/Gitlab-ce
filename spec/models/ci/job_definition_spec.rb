# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::JobDefinition, feature_category: :continuous_integration do
  let_it_be(:project) { create(:project) }
  let_it_be(:job_definition) { create(:ci_job_definition, project: project) }

  subject { job_definition }

  it_behaves_like 'cleanup by a loose foreign key' do
    let!(:model) { create(:ci_job_definition, project: project) }
    let!(:parent) { model.project }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:project) }
    it { is_expected.to have_many(:jobs) }
    it { is_expected.to have_many(:job_definition_instances) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:project) }

    describe 'config validation' do
      subject(:job_definition) { build(:ci_job_definition, project: project, config: config) }

      context 'with valid config' do
        let(:config) { { options: { script: ['echo test'] } } }

        it { is_expected.to be_valid }
      end

      context 'with invalid config structure' do
        let(:config) { 'invalid' }

        it 'is invalid' do
          expect(job_definition).not_to be_valid
          expect(job_definition.errors[:config]).to include('must be a valid json schema')
        end
      end
    end
  end

  describe 'constants' do
    describe 'CONFIG_ATTRIBUTES' do
      it 'defines the correct attributes in order' do
        expect(described_class::CONFIG_ATTRIBUTES).to eq([
          :options,
          :yaml_variables,
          :id_tokens,
          :secrets,
          :interruptible
        ])
      end
    end
  end

  describe '.sanitize_and_checksum' do
    let(:config) do
      {
        options: { script: ['echo test'] },
        yaml_variables: [{ key: 'VAR', value: 'value' }],
        id_tokens: { TEST_TOKEN: { aud: 'https://gitlab.com' } },
        secrets: { TEST_SECRET: { gitlab_secrets_manager: { name: 'foo' } } },
        interruptible: true,
        extra_field: 'should be ignored'
      }
    end

    subject(:result) { described_class.sanitize_and_checksum(config) }

    it 'returns a hash with config and checksum' do
      expect(result).to be_a(Hash)
      expect(result[:config]).to be_present
      expect(result[:checksum]).to be_present
    end

    it 'includes only config with CONFIG_ATTRIBUTES' do
      expect(result[:config].keys).to match_array(described_class::CONFIG_ATTRIBUTES)
    end

    it 'generates consistent checksum for same data' do
      checksum1 = described_class.sanitize_and_checksum(config)[:checksum]
      checksum2 = described_class.sanitize_and_checksum(config)[:checksum]

      expect(checksum1).to eq(checksum2)
    end

    it 'generates different checksums for different data' do
      config2 = config.merge(options: { script: ['echo different'] })

      checksum1 = described_class.sanitize_and_checksum(config)[:checksum]
      checksum2 = described_class.sanitize_and_checksum(config2)[:checksum]

      expect(checksum1).not_to eq(checksum2)
    end

    it 'symbolizes keys in the result' do
      string_key_config = { 'options' => { 'script' => ['echo test'] } }
      result = described_class.sanitize_and_checksum(string_key_config)[:config]

      expect(result).to have_key(:options)
      expect(result).not_to have_key('options')
    end

    describe 'checksum calculation' do
      it 'uses SHA256 for checksum' do
        expect(result[:checksum]).to match(/\A[a-f0-9]{64}\z/)
      end

      it 'preserves attribute order for consistent checksum' do
        # Create two configs with same data but different key order
        config1 = {
          interruptible: true,
          options: { script: ['test'] },
          yaml_variables: [{ key: 'VAR', value: 'val' }]
        }

        config2 = {
          yaml_variables: [{ key: 'VAR', value: 'val' }],
          options: { script: ['test'] },
          interruptible: true
        }

        checksum1 = described_class.sanitize_and_checksum(config1)[:checksum]
        checksum2 = described_class.sanitize_and_checksum(config2)[:checksum]

        expect(checksum1).to eq(checksum2)
      end
    end
  end
end
