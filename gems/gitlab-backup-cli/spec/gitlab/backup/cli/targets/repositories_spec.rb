# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Backup::Cli::Targets::Repositories do
  let(:strategy) { double('strategy') }
  let(:options) { {} }
  let(:storages) { ['default'] }
  let(:paths) { ['group/project'] }
  let(:skip_paths) { ['group/skip_project'] }

  subject { described_class.new(strategy: strategy, options: options, storages: storages, paths: paths, skip_paths: skip_paths) }

  describe '#initialize' do
    it 'sets the correct attributes' do
      expect(subject.instance_variable_get(:@strategy)).to eq(strategy)
      expect(subject.instance_variable_get(:@storages)).to eq(storages)
      expect(subject.instance_variable_get(:@paths)).to eq(paths)
      expect(subject.instance_variable_get(:@skip_paths)).to eq(skip_paths)
    end
  end

  describe '#dump' do
    let(:destination_path) { '/path/to/backup' }
    let(:backup_id) { '123456' }

    it 'calls strategy methods and enqueues consecutive backups' do
      expect(strategy).to receive(:start).with(:create, destination_path, backup_id: backup_id)
      expect(subject).to receive(:enqueue_consecutive)
      expect(strategy).to receive(:finish!)

      subject.dump(destination_path, backup_id)
    end
  end

  describe '#restore' do
    let(:destination_path) { '/path/to/restore' }
    let(:backup_id) { '123456' }

    it 'calls strategy methods, enqueues consecutive restores, and restores object pools' do
      expect(strategy).to receive(:start).with(:restore, destination_path, remove_all_repositories: anything, backup_id: backup_id)
      expect(subject).to receive(:enqueue_consecutive)
      expect(strategy).to receive(:finish!)
      expect(subject).to receive(:restore_object_pools)

      subject.restore(destination_path, backup_id)
    end
  end

  describe '#remove_all_repositories' do
    context 'when paths are present' do
      it 'returns nil' do
        expect(subject.send(:remove_all_repositories)).to be_nil
      end
    end

    context 'when paths are empty and storages are present' do
      let(:paths) { [] }

      it 'returns storages' do
        expect(subject.send(:remove_all_repositories)).to eq(storages)
      end
    end

    context 'when paths and storages are empty' do
      let(:paths) { [] }
      let(:storages) { [] }

      it 'returns all repository storages from config' do
        allow(Gitlab.config.repositories).to receive(:storages).and_return({ 'default' => {}, 'secondary' => {} })
        expect(subject.send(:remove_all_repositories)).to eq(['default', 'secondary'])
      end
    end
  end

  describe '#enqueue_consecutive' do
    it 'calls enqueue_consecutive_projects and enqueue_consecutive_snippets' do
      expect(subject).to receive(:enqueue_consecutive_projects)
      expect(subject).to receive(:enqueue_consecutive_snippets)

      subject.send(:enqueue_consecutive)
    end
  end

  describe '#enqueue_project' do
    let(:project) { double('project', design_management_repository: nil) }

    it 'enqueues project and wiki repositories' do
      expect(strategy).to receive(:enqueue).with(project, Gitlab::GlRepository::PROJECT)
      expect(strategy).to receive(:enqueue).with(project, Gitlab::GlRepository::WIKI)

      subject.send(:enqueue_project, project)
    end

    context 'when project has design management repository' do
      let(:design_repo) { double('design_repo') }

      before do
        allow(project).to receive(:design_management_repository).and_return(design_repo)
      end

      it 'enqueues design repository' do
        expect(strategy).to receive(:enqueue).with(project, Gitlab::GlRepository::PROJECT)
        expect(strategy).to receive(:enqueue).with(project, Gitlab::GlRepository::WIKI)
        expect(strategy).to receive(:enqueue).with(design_repo, Gitlab::GlRepository::DESIGN)

        subject.send(:enqueue_project, project)
      end
    end
  end

  describe '#enqueue_snippet' do
    let(:snippet) { double('snippet') }

    it 'enqueues snippet repository' do
      expect(strategy).to receive(:enqueue).with(snippet, Gitlab::GlRepository::SNIPPET)

      subject.send(:enqueue_snippet, snippet)
    end
  end
end
