# frozen_string_literal: true

RSpec.describe Gitlab::Backup::Cli::Options do
  describe '#initialize' do
    context 'with default options' do
      subject(:options) { described_class.new }

      it 'sets default values for all attributes' do
        expect(options.backup_id).to be_nil
        expect(options.force).to be false
        expect(options.incremental).to be false
        expect(options.container_registry_bucket).to be_nil
        expect(options.max_parallelism).to be_nil
        expect(options.max_storage_parallelism).to be_nil
        expect(options.remote_directory).to be_nil
        expect(options.repository_paths).to eq([])
        expect(options.repository_storages).to eq([])
        expect(options.skip_repository_paths).to eq([])
        expect(options.service_account_file).to be_nil
        expect(options.strategy).to eq(Gitlab::Backup::Cli::Strategy::STREAM)
      end
    end

    context 'with custom options' do
      let(:custom_options) do
        {
          backup_id: 'custom_backup',
          force: true,
          incremental: true,
          container_registry_bucket: 'custom_bucket',
          max_parallelism: 5,
          max_storage_parallelism: 3,
          remote_directory: '/custom/directory',
          repository_paths: ['path1', 'path2'],
          repository_storages: ['storage1', 'storage2'],
          skip_repository_paths: ['skip1', 'skip2'],
          service_account_file: '/path/to/service_account.json',
          strategy: Gitlab::Backup::Cli::Strategy::COPY
        }
      end

      subject(:options) { described_class.new(option_values: custom_options) }

      it 'sets custom values for all attributes' do
        expect(options.backup_id).to eq('custom_backup')
        expect(options.force).to be true
        expect(options.incremental).to be true
        expect(options.container_registry_bucket).to eq('custom_bucket')
        expect(options.max_parallelism).to eq(5)
        expect(options.max_storage_parallelism).to eq(3)
        expect(options.remote_directory).to eq('/custom/directory')
        expect(options.repository_paths).to eq(['path1', 'path2'])
        expect(options.repository_storages).to eq(['storage1', 'storage2'])
        expect(options.skip_repository_paths).to eq(['skip1', 'skip2'])
        expect(options.service_account_file).to eq('/path/to/service_account.json')
        expect(options.strategy).to eq(Gitlab::Backup::Cli::Strategy::COPY)
      end
    end
  end

  describe 'alias methods' do
    subject(:options) { described_class.new(option_values: { force: true, incremental: true }) }

    it 'aliases #force? to #force' do
      expect(options.force?).to be true
    end

    it 'aliases #incremental? to #incremental' do
      expect(options.incremental?).to be true
    end
  end
end
