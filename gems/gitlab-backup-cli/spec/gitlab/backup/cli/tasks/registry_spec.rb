# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Tasks::Registry do
  let(:options) { double('options') }
  let(:context) { double('context') }
  let(:registry) { described_class.new(options: options, context: context) }

  describe '.id' do
    it 'returns the correct id' do
      expect(described_class.id).to eq('registry')
    end
  end

  describe '#enabled' do
    it 'returns the registry enabled status from Gitlab config' do
      allow(Gitlab.config.registry).to receive(:enabled).and_return(true)
      expect(registry.enabled).to be true
    end
  end

  describe '#human_name' do
    it 'returns the correct human-readable name' do
      expect(registry.human_name).to eq('container registry images')
    end
  end

  describe '#destination_path' do
    it 'returns the correct destination path' do
      expect(registry.destination_path).to eq('registry.tar.gz')
    end
  end

  describe '#object_storage?' do
    context 'when container_registry_bucket is set' do
      before do
        allow(options).to receive(:container_registry_bucket).and_return('some-bucket')
      end

      it 'returns true' do
        expect(registry.object_storage?).to be true
      end
    end

    context 'when container_registry_bucket is not set' do
      before do
        allow(options).to receive(:container_registry_bucket).and_return(nil)
      end

      it 'returns false' do
        expect(registry.object_storage?).to be false
      end
    end
  end

  describe '#config' do
    let(:source_context) { instance_double(Gitlab::Backup::Cli::SourceContext) }
    let(:object_store_config) { double('object_store_config') }

    before do
      allow(Gitlab::Backup::Cli::SourceContext).to receive(:new).and_return(source_context)
      allow(source_context).to receive(:config).with('object_store').and_return(object_store_config)
      allow(object_store_config).to receive(:connection).and_return({ key: 'value' })
      allow(options).to receive(:container_registry_bucket).and_return('my-bucket')
    end

    it 'returns the correct config' do
      expected_config = {
        object_store: {
          connection: { key: 'value' },
          remote_directory: 'my-bucket'
        }
      }

      expect(registry.config.to_h).to eq(expected_config)
    end
  end

  describe '#target' do
    let(:files_target) { instance_double(Gitlab::Backup::Cli::Targets::Files) }

    before do
      allow(context).to receive(:registry_path).and_return('/path/to/registry')
      allow(Gitlab::Backup::Cli::Targets::Files).to receive(:new).and_return(files_target)
      allow(registry).to receive(:check_object_storage).and_return(files_target)
    end

    it 'returns the correct target' do
      expect(registry.send(:target)).to eq(files_target)
    end

    it 'creates a Files target with the correct parameters' do
      expect(Gitlab::Backup::Cli::Targets::Files).to receive(:new).with('/path/to/registry', context: context, options: options)
      registry.send(:target)
    end

    it 'checks object storage' do
      expect(registry).to receive(:check_object_storage).with(files_target)
      registry.send(:target)
    end
  end

  describe '#storage_path' do
    it 'returns the registry path from the context' do
      allow(context).to receive(:registry_path).and_return('/path/to/registry')
      expect(registry.send(:storage_path)).to eq('/path/to/registry')
    end
  end
end
