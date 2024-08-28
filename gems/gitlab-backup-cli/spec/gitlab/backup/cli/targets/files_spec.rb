# frozen_string_literal: true

require 'spec_helper'
require 'open3'

RSpec.describe Gitlab::Backup::Cli::Targets::Files do
  let(:storage_path) { '/path/to/storage' }
  let(:context) { build_fake_context }
  let(:options) { instance_double(Gitlab::Backup::Cli::Options) }
  let(:excludes) { ['exclude1', 'exclude2'] }
  let(:subject) { described_class.new(storage_path, context, options: options, excludes: excludes) }

  describe '#initialize' do
    it 'sets the storage path and excludes' do
      expect(subject.instance_variable_get(:@storage_path)).to eq(storage_path)
      expect(subject.excludes).to eq(excludes)
    end
  end

  describe '#dump' do
    let(:path) { '/path/to/backup' }
    let(:backup_id) { 'backup_123' }
    let(:popen_class) { class_double("Gitlab::Popen") }
    let(:tar_utils) { instance_double(Gitlab::Backup::Cli::Utils::Tar) }
    let(:shell_pipeline) { class_double(Gitlab::Backup::Cli::Shell::Pipeline) }
    let(:compress_command) { instance_double(Gitlab::Backup::Cli::Shell::Command) }

    before do
      allow(Gitlab::Backup::Cli::Utils::Tar).to receive(:new).and_return(tar_utils)
      allow(Gitlab::Backup::Cli::Shell::Command).to receive(:new).and_return(compress_command)
      allow(FileUtils).to receive(:mkdir_p)
      allow(FileUtils).to receive(:rm_f)
      allow(File).to receive(:realpath).and_return('/real/path')
    end

    context 'when strategy is COPY' do
      before do
        allow(options).to receive(:strategy).and_return(Gitlab::Backup::Cli::Strategy::COPY)
        allow(popen_class).to receive(:popen).and_return(['', 0])
      end

      it 'uses rsync and tar commands' do
        expect(popen_class).to receive(:popen).with(array_including('rsync'))
        expect(tar_utils).to receive(:pack_cmd)
        expect(shell_pipeline).to receive(:new).and_return(double(run_pipeline!: double(status_list: [0, 0], stderr: '')))

        subject.dump(path, backup_id)
      end
    end

    context 'when strategy is not COPY' do
      before do
        allow(options).to receive(:strategy).and_return(Gitlab::Backup::Cli::Strategy::STREAM)
      end

      it 'uses only tar command' do
        expect(tar_utils).to receive(:pack_cmd)
        expect(shell_pipeline).to receive(:new).and_return(double(run_pipeline!: double(status_list: [0, 0], stderr: '')))

        subject.dump(path, backup_id)
      end
    end
  end

  describe '#restore' do
    let(:path) { '/path/to/backup.tar.gz' }
    let(:tar_utils) { instance_double(Gitlab::Backup::Cli::Utils::Tar) }
    let(:shell_pipeline) { class_double(Gitlab::Backup::Cli::Shell::Pipeline) }
    let(:decompress_command) { instance_double(Gitlab::Backup::Cli::Shell::Command) }

    before do
      allow(Gitlab::Backup::Cli::Utils::Tar).to receive(:new).and_return(tar_utils)
      allow(Gitlab::Backup::Cli::Shell::Command).to receive(:new).and_return(decompress_command)
      allow(subject).to receive(:backup_existing_files_dir)
      allow(File).to receive(:realpath).and_return('/real/path')
    end

    it 'runs decompress and tar commands' do
      expect(tar_utils).to receive(:extract_cmd)
      expect(shell_pipeline).to receive(:new).and_return(double(run_pipeline!: double(status_list: [0, 0], stderr: '')))

      subject.restore(path, nil)
    end

    it 'raises an error if restore fails' do
      allow(shell_pipeline).to receive(:new).and_return(double(run_pipeline!: double(status_list: [1, 1], stderr: 'Error')))

      expect { subject.restore(path, nil) }.to raise_error(Gitlab::Backup::Cli::Error)
    end
  end

  describe '#noncritical_warning?' do
    it 'returns true for non-critical warnings' do
      warning = 'tar: .: Cannot mkdir: No such file or directory'
      expect(subject.noncritical_warning?(warning)).to be true
    end

    it 'returns false for critical warnings' do
      warning = 'Critical error occurred'
      expect(subject.noncritical_warning?(warning)).to be false
    end
  end

  describe '#pipeline_succeeded?' do
    let(:tar_status) { double(success?: true, exitstatus: 0) }
    let(:compress_status) { double(success?: true) }

    it 'returns true when both tar and compress succeed' do
      expect(subject.pipeline_succeeded?(tar_status: tar_status, compress_status: compress_status, output: '')).to be true
    end

    it 'returns false when compress fails' do
      allow(compress_status).to receive(:success?).and_return(false)
      expect(subject.pipeline_succeeded?(tar_status: tar_status, compress_status: compress_status, output: '')).to be false
    end

    it 'returns true when tar exits with status 1 and compress succeeds' do
      allow(tar_status).to receive(:success?).and_return(false)
      allow(tar_status).to receive(:exitstatus).and_return(1)
      expect(subject.pipeline_succeeded?(tar_status: tar_status, compress_status: compress_status, output: '')).to be true
    end
  end
end
