# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::Packages do
  let(:context) { double('context', packages_path: '/path/to/packages') }
  let(:options) { {} }
  let(:packages_task) { described_class.new(context: context, options: options) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('packages')
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(packages_task.human_name).to eq('packages')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(packages_task.destination_path).to eq('packages.tar.gz')
    end
  end

  describe '#target' do
    let(:files_target) { instance_double(Gitlab::Backup::Cli::Targets::Files) }

    before do
      allow(Gitlab::Backup::Cli::Targets::Files).to receive(:new).and_return(files_target)
      allow(packages_task).to receive(:check_object_storage).and_return(files_target)
    end

    it 'creates a Files target with correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new).with(
        '/path/to/packages',
        context: context,
        options: options,
        excludes: ['tmp']
      )

      packages_task.send(:target)
    end

    it 'checks object storage' do
      expect(packages_task).to receive(:check_object_storage).with(files_target)

      packages_task.send(:target)
    end
  end

  describe '#storage_path' do
    it 'returns the packages path from the context' do
      expect(packages_task.send(:storage_path)).to eq('/path/to/packages')
    end
  end
end
