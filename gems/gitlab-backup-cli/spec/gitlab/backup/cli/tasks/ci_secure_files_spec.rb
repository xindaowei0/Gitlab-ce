# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::CiSecureFiles do
  let(:context) { double('context', ci_secure_files_path: '/path/to/ci_secure_files') }
  let(:options) { {} }
  subject { described_class.new(context: context, options: options) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('ci_secure_files')
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(subject.human_name).to eq('ci secure files')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(subject.destination_path).to eq('ci_secure_files.tar.gz')
    end
  end

  describe '#target' do
    let(:files_target) { instance_double(Gitlab::Backup::Cli::Targets::Files) }

    before do
      allow(Gitlab::Backup::Cli::Targets::Files).to receive(:new).and_return(files_target)
      allow(subject).to receive(:check_object_storage).and_return(files_target)
    end

    it 'creates a Files target with correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new).with(
        '/path/to/ci_secure_files',
        context: context,
        options: options,
        excludes: ['tmp']
      )
      subject.send(:target)
    end

    it 'checks object storage' do
      expect(subject).to receive(:check_object_storage).with(files_target)
      subject.send(:target)
    end
  end

  describe '#storage_path' do
    it 'returns the correct storage path from context' do
      expect(subject.send(:storage_path)).to eq('/path/to/ci_secure_files')
    end
  end
end
