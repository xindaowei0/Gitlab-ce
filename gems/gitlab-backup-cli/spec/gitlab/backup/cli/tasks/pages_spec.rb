# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::Pages do
  let(:context) { double('context', pages_path: '/path/to/pages') }
  let(:options) { {} }
  let(:pages_task) { described_class.new(context: context, options: options) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('pages')
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(pages_task.human_name).to eq('pages')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(pages_task.destination_path).to eq('pages.tar.gz')
    end
  end

  describe '#storage_path' do
    it 'returns the pages path from the context' do
      expect(pages_task.send(:storage_path)).to eq('/path/to/pages')
    end
  end

  describe '#target' do
    let(:files_target) { instance_double(Gitlab::Backup::Cli::Targets::Files) }

    before do
      allow(Gitlab::Backup::Cli::Targets::Files).to receive(:new).and_return(files_target)
      allow(pages_task).to receive(:check_object_storage).and_return(files_target)
    end

    it 'creates a Files target with correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new).with(
        '/path/to/pages',
        context: context,
        options: options,
        excludes: [described_class::LEGACY_PAGES_TMP_PATH]
      )

      pages_task.send(:target)
    end

    it 'checks object storage for the target' do
      expect(pages_task).to receive(:check_object_storage).with(files_target)

      pages_task.send(:target)
    end
  end
end
