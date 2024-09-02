# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::Artifacts do
  let(:context) { double('context', ci_job_artifacts_path: '/path/to/artifacts') }
  let(:options) { {} }
  let(:artifacts) { described_class.new(context: context, options: options) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('artifacts')
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(artifacts.human_name).to eq('artifacts')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(artifacts.destination_path).to eq('artifacts.tar.gz')
    end
  end

  describe '#target' do
    let(:files_target) { instance_double(Gitlab::Backup::Cli::Targets::Files) }

    before do
      allow(Gitlab::Backup::Cli::Targets::Files).to receive(:new).and_return(files_target)
      allow(artifacts).to receive(:check_object_storage).and_return(files_target)
    end

    it 'creates a Files target with correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new).with(
        '/path/to/artifacts',
        context: context,
        options: options,
        excludes: ['tmp']
      )

      artifacts.send(:target)
    end

    it 'checks object storage' do
      expect(artifacts).to receive(:check_object_storage).with(files_target)

      artifacts.send(:target)
    end
  end

  describe '#storage_path' do
    it 'returns the correct storage path from context' do
      expect(artifacts.send(:storage_path)).to eq('/path/to/artifacts')
    end
  end
end
