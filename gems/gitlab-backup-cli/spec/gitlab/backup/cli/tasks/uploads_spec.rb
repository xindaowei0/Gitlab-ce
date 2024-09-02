# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::Uploads do
  let(:context) { double('context', upload_path: '/path/to/uploads') }
  let(:options) { {} }
  let(:uploads) { described_class.new(context: context, options: options) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('uploads')
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(uploads.human_name).to eq('uploads')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(uploads.destination_path).to eq('uploads.tar.gz')
    end
  end

  describe '#target' do
    let(:files_target) { instance_double(Gitlab::Backup::Cli::Targets::Files) }

    before do
      allow(Gitlab::Backup::Cli::Targets::Files).to receive(:new).and_return(files_target)
      allow(uploads).to receive(:check_object_storage).and_return(files_target)
    end

    it 'creates a Files target with correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new).with(
        '/path/to/uploads',
        context: context,
        options: options,
        excludes: ['tmp']
      )

      uploads.send(:target)
    end

    it 'checks object storage' do
      expect(uploads).to receive(:check_object_storage).with(files_target)

      uploads.send(:target)
    end
  end

  describe '#storage_path' do
    it 'returns the upload path from the context' do
      expect(uploads.send(:storage_path)).to eq('/path/to/uploads')
    end
  end
end
