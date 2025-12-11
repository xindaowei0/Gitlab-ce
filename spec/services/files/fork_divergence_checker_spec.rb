# frozen_string_literal: true

require "spec_helper"

RSpec.describe Files::ForkDivergenceChecker, feature_category: :source_code_management do
  include ProjectForksHelper

  let(:user) { create(:user) }
  let(:upstream_project) { create(:project, :repository) }
  let(:forked_project) do
    upstream_project.add_maintainer(user)
    fork_project(upstream_project, user, repository: true)
  end

  let(:start_branch) { 'master' }
  let(:branch_name) { 'feature-branch' }
  let(:target_project) { upstream_project }

  subject(:checker) do
    described_class.new(
      project: forked_project,
      target_project: target_project,
      start_branch: start_branch,
      original_branch: branch_name
    )
  end

  describe '#fork_scenario_exists?' do
    context 'when all fork scenario conditions are met' do
      it 'returns true' do
        expect(checker.fork_scenario_exists?).to be true
      end
    end

    context 'when target_project is nil' do
      let(:target_project) { nil }

      it 'returns false' do
        expect(checker.fork_scenario_exists?).to be false
      end
    end

    context 'when target_project is the same as project' do
      let(:target_project) { forked_project }

      it 'returns false' do
        expect(checker.fork_scenario_exists?).to be false
      end
    end

    context 'when start_branch is nil' do
      let(:start_branch) { nil }

      it 'returns false' do
        expect(checker.fork_scenario_exists?).to be false
      end
    end
  end

  describe '#editing_existing_branch?' do
    context 'when branch_name equals start_branch' do
      let(:branch_name) { start_branch }

      it 'returns true' do
        expect(checker.editing_existing_branch?).to be true
      end
    end

    context 'when branch_name differs from start_branch' do
      let(:branch_name) { 'different-branch' }

      it 'returns false' do
        expect(checker.editing_existing_branch?).to be false
      end
    end
  end

  describe '#fork_ahead_of_upstream?' do
    context 'when fork has commits ahead of upstream' do
      before do
        # Create a commit in the fork that doesn't exist in upstream
        forked_project.repository.create_file(
          user,
          'ahead-new-file.txt',
          'content',
          message: 'Add new file',
          branch_name: start_branch
        )
      end

      it 'returns true' do
        expect(checker.fork_ahead_of_upstream?).to be true
      end
    end

    context 'when fork is behind upstream' do
      before do
        # Create a commit in upstream that doesn't exist in fork
        upstream_project.repository.create_file(
          user,
          'behind-upstream-file.txt',
          'content',
          message: 'Add upstream file',
          branch_name: start_branch
        )
      end

      it 'returns false' do
        expect(checker.fork_ahead_of_upstream?).to be false
      end
    end

    context 'when fork_commit is nil' do
      before do
        allow(forked_project.repository).to receive(:commit).and_return(nil)
      end

      it 'returns false' do
        expect(checker.fork_ahead_of_upstream?).to be false
      end
    end

    context 'when upstream_commit is nil' do
      before do
        allow(upstream_project.repository).to receive(:commit).and_return(nil)
      end

      it 'returns false' do
        expect(checker.fork_ahead_of_upstream?).to be false
      end
    end

    context 'when both fork_commit and upstream_commit are nil' do
      before do
        allow(forked_project.repository).to receive(:commit).and_return(nil)
        allow(upstream_project.repository).to receive(:commit).and_return(nil)
      end

      it 'returns false' do
        expect(checker.fork_ahead_of_upstream?).to be false
      end
    end
  end

  describe '#fork_commit' do
    it 'returns the commit from the fork repository' do
      expect(checker.fork_commit).to be_a(Commit)
      expect(checker.fork_commit.sha).to eq(forked_project.repository.commit(start_branch).sha)
    end

    it 'caches the commit result' do
      first_call = checker.fork_commit
      second_call = checker.fork_commit

      expect(first_call).to equal(second_call)
    end

    context 'when branch does not exist' do
      let(:start_branch) { 'non-existent-branch' }

      it 'returns nil' do
        expect(checker.fork_commit).to be_nil
      end
    end
  end

  describe '#upstream_commit' do
    it 'returns the commit from the upstream repository' do
      expect(checker.upstream_commit).to be_a(Commit)
      expect(checker.upstream_commit.sha).to eq(upstream_project.repository.commit(start_branch).sha)
    end

    it 'caches the commit result' do
      first_call = checker.upstream_commit
      second_call = checker.upstream_commit

      expect(first_call).to equal(second_call)
    end

    context 'when branch does not exist' do
      let(:start_branch) { 'non-existent-branch' }

      it 'returns nil' do
        expect(checker.upstream_commit).to be_nil
      end
    end

    context 'when target_project is nil' do
      let(:target_project) { nil }

      it 'returns nil without attempting to access repository' do
        expect(checker.upstream_commit).to be_nil
      end

      it 'does not raise an error' do
        expect { checker.upstream_commit }.not_to raise_error
      end
    end
  end

  describe '#diverged?' do
    context 'when target_project is nil' do
      let(:target_project) { nil }

      it 'returns false' do
        expect(checker.diverged?).to be false
      end
    end

    context 'when not a fork scenario' do
      let(:target_project) { forked_project }

      it 'returns false' do
        expect(checker.diverged?).to be false
      end
    end

    context 'when fork is not ahead of upstream' do
      before do
        # Ensure fork is behind by creating a commit in upstream
        upstream_project.repository.create_file(
          user,
          'check-upstream-only-file.txt',
          'content',
          message: 'Add upstream only file for check test',
          branch_name: start_branch
        )
      end

      it 'returns false' do
        expect(checker.diverged?).to be false
      end
    end

    context 'when fork and upstream commits are identical' do
      it 'returns false' do
        expect(checker.diverged?).to be false
      end
    end

    context 'when fork is ahead of upstream' do
      before do
        forked_project.repository.create_file(
          user,
          'check-fork-file.txt',
          'content',
          message: 'Add fork file for check test',
          branch_name: start_branch
        )
      end

      it 'returns true' do
        expect(checker.diverged?).to be true
      end
    end

    context 'when fork is ahead and editing existing branch' do
      let(:branch_name) { start_branch }

      before do
        forked_project.repository.create_file(
          user,
          'check-fork-file.txt',
          'content',
          message: 'Add fork file for check test',
          branch_name: start_branch
        )
      end

      it 'returns true' do
        expect(checker.diverged?).to be true
      end
    end
  end
end
