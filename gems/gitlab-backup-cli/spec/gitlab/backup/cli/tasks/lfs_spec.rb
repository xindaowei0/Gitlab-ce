# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::Lfs do
  let(:context) { double('context', ci_lfs_path: '/path/to/lfs') }
  let(:options) { {} }
  let(:lfs_task) { described_class.new(context: context, options: options) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('lfs')
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(lfs_task.human_name).to eq('lfs objects')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(lfs_task.destination_path).to eq('lfs.tar.gz')
    end
  end

  describe '#target' do
    let(:files_target) { instance_double(Gitlab::Backup::Cli::Targets::Files) }

    before do
      allow(Gitlab::Backup::Cli::Targets::Files).to receive(:new).and_return(files_target)
      allow(lfs_task).to receive(:check_object_storage).and_return(files_target)
    end

    it 'creates a Files target with the correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new).with(
        '/path/to/lfs',
        context: context,
        options: options
      )

      lfs_task.send(:target)
    end

    it 'checks object storage for the target' do
      expect(lfs_task).to receive(:check_object_storage).with(files_target)

      lfs_task.send(:target)
    end
  end

  describe '#storage_path' do
    it 'returns the correct storage path from the context' do
      expect(lfs_task.send(:storage_path)).to eq('/path/to/lfs')
    end
  end
end
