# frozen_string_literal: true

require 'spec_helper'

RSpec.describe TreePresenter, feature_category: :source_code_management do
  let_it_be(:project) { create(:project, :repository) } # rubocop:disable RSpec/FactoryBot/AvoidCreate -- Need persisted objects
  let(:repository) { project.repository }
  let(:user) { project.first_owner }

  let(:ref) { 'HEAD' }
  let(:path) { 'lib' }

  let(:commit) { repository.commit(ref) }
  let(:tree) do
    repository.tree(ref, path).tap do |t|
      # manually assign the sha for testing like blobs do
      t.sha = commit.sha
    end
  end

  subject(:presenter) { described_class.new(tree, current_user: user) }

  describe '#permalink_path' do
    it 'returns the permalink path with commit SHA and directory path' do
      expect(presenter.permalink_path).to eq("/#{project.full_path}/-/tree/#{commit.sha}/#{path}")
    end

    context 'when tree path is empty (root tree)' do
      let(:path) { '' }

      it 'returns the permalink path pointing to the commit SHA only' do
        expect(presenter.permalink_path).to eq("/#{project.full_path}/-/tree/#{commit.sha}/")
      end
    end

    context 'when tree has no sha' do
      before do
        tree.sha = nil
      end

      it 'raises a descriptive error' do
        expect { presenter.permalink_path }.to raise_error(
          Gitlab::Graphql::Errors::ArgumentError,
          /Missing commit SHA for tree/
        )
      end
    end
  end

  describe '#trees' do
    it 'decorates tree entries with TreeEntryRepresentation' do
      expect(Gitlab::Graphql::Representation::TreeEntry).to receive(:decorate).with(tree.trees, repository)
      presenter.trees
    end
  end

  describe '#blobs' do
    it 'decorates blobs with TreeEntryRepresentation' do
      expect(Gitlab::Graphql::Representation::TreeEntry).to receive(:decorate).with(tree.blobs, repository)
      presenter.blobs
    end
  end

  describe '#submodules' do
    it 'decorates submodules with SubmoduleTreeEntryRepresentation' do
      expect(Gitlab::Graphql::Representation::SubmoduleTreeEntry).to receive(:decorate).with(tree.submodules, tree)
      presenter.submodules
    end
  end
end
