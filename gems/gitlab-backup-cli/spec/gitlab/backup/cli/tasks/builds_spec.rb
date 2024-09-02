# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::Builds do
  let(:context) { double('context', ci_builds_path: '/path/to/ci/builds') }
  let(:options) { {} }
  let(:builds_task) { described_class.new(context: context, options: options) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('builds')
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(builds_task.human_name).to eq('builds')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(builds_task.destination_path).to eq('builds.tar.gz')
    end
  end

  describe '#target' do
    it 'returns an instance of Gitlab::Backup::Cli::Targets::Files' do
      expect(builds_task.send(:target)).to be_an_instance_of(Gitlab::Backup::Cli::Targets::Files)
    end

    it 'initializes the target with correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new)
        .with('/path/to/ci/builds', context: context, options: options)
        .and_call_original

      builds_task.send(:target)
    end
  end

  describe '#storage_path' do
    it 'returns the correct storage path from the context' do
      expect(builds_task.send(:storage_path)).to eq('/path/to/ci/builds')
    end
  end
end
