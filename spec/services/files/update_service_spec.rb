# frozen_string_literal: true

require "spec_helper"

RSpec.describe Files::UpdateService, feature_category: :source_code_management do
  subject(:update_service) { described_class.new(project, user, commit_params) }

  let(:project) { create(:project, :repository) }
  let(:user) { create(:user, :commit_email) }
  let(:file_path) { 'files/ruby/popen.rb' }
  let(:new_contents) { 'New Content' }
  let(:branch_name) { project.default_branch }
  let(:start_branch) { project.default_branch }
  let(:last_commit_sha) { nil }
  let(:commit) { project.repository.commit }

  let(:commit_params) do
    {
      file_path: file_path,
      commit_message: "Update File",
      file_content: new_contents,
      file_content_encoding: "text",
      last_commit_sha: last_commit_sha,
      start_project: project,
      start_branch: start_branch,
      branch_name: branch_name
    }
  end

  before do
    project.add_maintainer(user)
  end

  describe "#execute" do
    let(:lfs_enabled) { nil }

    before do
      allow(project).to receive(:lfs_enabled?).and_return(lfs_enabled)
    end

    context 'with LFS disabled' do
      let(:lfs_enabled) { false }

      context "when the file's last commit sha is earlier than the latest change for that branch" do
        let(:last_commit_sha) { Gitlab::Git::Commit.last_for_path(project.repository, project.default_branch, file_path).parent_id }

        it "returns a hash with the correct error message and a :error status" do
          expect { update_service.execute }
            .to raise_error(
              Files::UpdateService::FileChangedError,
              "You are attempting to update a file that has changed since you started editing it."
            )
        end

        it "does not create a new commit when file has changed" do
          initial_head_sha = project.repository.commit(project.default_branch).sha

          begin
            update_service.execute
          rescue Files::UpdateService::FileChangedError
            # Expected error
          end

          expect(project.repository.commit(project.default_branch).sha).to eq(initial_head_sha)
        end

        it "validates and raises error before attempting to update" do
          expect(project.repository).not_to receive(:update_file)

          expect { update_service.execute }
            .to raise_error(Files::UpdateService::FileChangedError)
        end
      end

      context "when validating file changes with last_commit_sha" do
        context "when file has been modified by another user" do
          let(:last_commit_sha) do
            # Simulate another user making a change after we started editing
            Gitlab::Git::Commit.last_for_path(project.repository, project.default_branch, file_path).parent_id
          end

          it "detects the file change and raises FileChangedError" do
            expect { update_service.execute }
              .to raise_error(
                Files::UpdateService::FileChangedError,
                /You are attempting to update a file that has changed since you started editing it/
              )
          end
        end

        context "when last_commit_sha is invalid" do
          let(:last_commit_sha) { 'invalid_sha' }

          it "successfully updates the file without raising FileChangedError" do
            results = update_service.execute

            expect(results[:status]).to match(:success)
          end
        end
      end

      context "when the file's last commit sha does match the supplied last_commit_sha" do
        let(:last_commit_sha) { Gitlab::Git::Commit.last_for_path(project.repository, project.default_branch, file_path).sha }

        it "returns a hash with the :success status" do
          results = update_service.execute

          expect(results[:status]).to match(:success)
        end

        it "updates the file with the new contents" do
          update_service.execute

          results = project.repository.blob_at_branch(project.default_branch, file_path)

          expect(results.data).to eq(new_contents)
        end

        it 'uses the commit email' do
          update_service.execute

          expect(user.commit_email).not_to eq(user.email)
          expect(commit.author_email).to eq(user.commit_email)
          expect(commit.committer_email).to eq(user.commit_email)
        end
      end

      context "when the last_commit_sha is not supplied" do
        it "returns a hash with the :success status" do
          results = update_service.execute

          expect(results[:status]).to match(:success)
        end

        it "updates the file with the new contents" do
          update_service.execute

          results = project.repository.blob_at_branch(project.default_branch, file_path)

          expect(results.data).to eq(new_contents)
        end
      end
    end

    context 'with LFS enabled' do
      let(:lfs_enabled) { true }
      let(:branch_name) { 'png-lfs' }
      let(:start_branch) { 'png-lfs' }
      let(:file_path) { 'files/images/emoji.png' }
      let(:last_commit_sha) { Gitlab::Git::Commit.last_for_path(project.repository, branch_name, file_path).sha }

      it 'creates an LFS pointer' do
        update_service.execute

        blob = project.repository.blob_at(branch_name, file_path)

        expect(blob.data).to start_with(Gitlab::Git::LfsPointerFile::VERSION_LINE)
      end
    end

    context 'when updating file with previous_path (rename)' do
      let(:previous_path) { 'files/ruby/popen.rb' }
      let(:new_file_path) { 'files/ruby/renamed_popen.rb' }
      let(:commit_params) do
        {
          file_path: new_file_path,
          previous_path: previous_path,
          commit_message: "Rename and update file",
          file_content: new_contents,
          file_content_encoding: "text",
          start_project: project,
          start_branch: start_branch,
          branch_name: branch_name
        }
      end

      it 'renames and updates the file' do
        results = update_service.execute

        expect(results[:status]).to match(:success)
        expect(project.repository.blob_at_branch(branch_name, new_file_path).data).to eq(new_contents)
        expect(project.repository.blob_at_branch(branch_name, previous_path)).to be_nil
      end

      it 'passes previous_path to repository.update_file' do
        expect(project.repository).to receive(:update_file).with(
          user,
          new_file_path,
          anything,
          hash_including(previous_path: previous_path)
        ).and_call_original

        update_service.execute
      end
    end

    context 'when updating file with execute_filemode' do
      let(:commit_params) do
        {
          file_path: file_path,
          commit_message: "Update file with execute permission",
          file_content: new_contents,
          file_content_encoding: "text",
          execute_filemode: true,
          start_project: project,
          start_branch: start_branch,
          branch_name: branch_name
        }
      end

      it 'sets the execute permission on the file' do
        results = update_service.execute

        expect(results[:status]).to match(:success)
      end

      it 'passes execute_filemode to repository.update_file' do
        expect(project.repository).to receive(:update_file).with(
          user,
          file_path,
          anything,
          hash_including(execute_filemode: true)
        ).and_call_original

        update_service.execute
      end
    end

    context 'when updating file with start_project' do
      let(:lfs_enabled) { false }
      let(:other_project) { create(:project, :repository) }
      let(:branch_name) { 'new-branch-from-other-project' }
      let(:commit_params) do
        {
          file_path: file_path,
          commit_message: "Update file from different project",
          file_content: new_contents,
          file_content_encoding: "text",
          start_project: other_project,
          start_branch: other_project.default_branch,
          branch_name: branch_name
        }
      end

      before do
        other_project.add_maintainer(user)
      end

      it 'uses the start_project for the operation' do
        results = update_service.execute

        expect(results[:status]).to eq(:success)
      end

      it 'passes start_project to repository.update_file' do
        expect(project.repository).to receive(:update_file).with(
          user,
          file_path,
          anything,
          hash_including(start_project: other_project, start_branch_name: other_project.default_branch)
        ).and_call_original

        update_service.execute
      end
    end

    context 'when updating file with author_name and author_email' do
      let(:custom_author_name) { 'Custom Author' }
      let(:custom_author_email) { 'custom@example.com' }
      let(:commit_params) do
        {
          file_path: file_path,
          commit_message: "Update file with custom author",
          file_content: new_contents,
          file_content_encoding: "text",
          author_name: custom_author_name,
          author_email: custom_author_email,
          start_project: project,
          start_branch: start_branch,
          branch_name: branch_name
        }
      end

      it 'uses the custom author information' do
        update_service.execute

        latest_commit = project.repository.commit(branch_name)
        expect(latest_commit.author_name).to eq(custom_author_name)
        expect(latest_commit.author_email).to eq(custom_author_email)
      end

      it 'passes author_name and author_email to repository.update_file' do
        expect(project.repository).to receive(:update_file).with(
          user,
          file_path,
          anything,
          hash_including(author_name: custom_author_name, author_email: custom_author_email)
        ).and_call_original

        update_service.execute
      end
    end

    context 'when working with a fork' do
      include ProjectForksHelper

      let(:forked_project) { fork_project(project, user, repository: true) }
      let(:target_project) { project }
      let(:commit_params) do
        {
          file_path: file_path,
          commit_message: "Update File",
          file_content: new_contents,
          file_content_encoding: "text",
          last_commit_sha: last_commit_sha,
          start_project: forked_project,
          start_branch: start_branch,
          branch_name: branch_name,
          target_project: target_project
        }
      end

      subject(:update_service) { described_class.new(forked_project, user, commit_params) }

      before do
        forked_project.add_maintainer(user)
      end

      context 'when the fork has diverged from upstream' do
        before do
          # Create a commit in the fork to make it diverge from upstream
          described_class.new(
            forked_project,
            user,
            file_path: file_path,
            commit_message: "Diverging commit",
            file_content: "Diverged content",
            start_project: forked_project,
            start_branch: forked_project.default_branch,
            branch_name: forked_project.default_branch
          ).execute
        end

        it 'raises ForkDivergedError' do
          expect { update_service.execute }
            .to raise_error(
              Files::BaseService::ForkDivergedError,
              "Can't edit this file. The fork and upstream project have diverged. Edit the file on the fork."
            )
        end
      end

      context 'when the fork has not diverged from upstream' do
        let(:last_commit_sha) { Gitlab::Git::Commit.last_for_path(forked_project.repository, forked_project.default_branch, file_path).sha }

        it 'successfully updates the file' do
          results = update_service.execute

          expect(results[:status]).to match(:success)
        end
      end

      context 'when target_project is not provided' do
        let(:commit_params) do
          {
            file_path: file_path,
            commit_message: "Update File",
            file_content: new_contents,
            file_content_encoding: "text",
            last_commit_sha: last_commit_sha,
            start_project: forked_project,
            start_branch: start_branch,
            branch_name: branch_name
          }
        end

        it 'does not raise ForkDivergedError' do
          expect { update_service.execute }.not_to raise_error
        end
      end

      context 'when target_project is the same as the project' do
        let(:commit_params) do
          {
            file_path: file_path,
            commit_message: "Update File",
            file_content: new_contents,
            file_content_encoding: "text",
            last_commit_sha: last_commit_sha,
            start_project: forked_project,
            start_branch: start_branch,
            branch_name: branch_name,
            target_project: forked_project
          }
        end

        it 'does not raise ForkDivergedError' do
          expect { update_service.execute }.not_to raise_error
        end
      end

      context 'when start_branch does not exist in fork' do
        let(:branch_name) { 'new-branch-from-non-existent' }
        let(:commit_params) do
          {
            file_path: file_path,
            commit_message: "Update File",
            file_content: new_contents,
            file_content_encoding: "text",
            start_project: forked_project,
            start_sha: forked_project.repository.commit.sha,
            branch_name: branch_name,
            target_project: target_project
          }
        end

        it 'does not raise ForkDivergedError' do
          expect { update_service.execute }.not_to raise_error
        end
      end

      context 'when start_branch does not exist in upstream' do
        before do
          # Create a branch only in the fork
          forked_project.repository.create_branch('fork-only-branch', forked_project.default_branch)
        end

        let(:branch_name) { 'new-branch-from-fork-only' }
        let(:commit_params) do
          {
            file_path: file_path,
            commit_message: "Update File",
            file_content: new_contents,
            file_content_encoding: "text",
            last_commit_sha: last_commit_sha,
            start_project: forked_project,
            start_branch: 'fork-only-branch',
            branch_name: branch_name,
            target_project: target_project
          }
        end

        it 'does not raise ForkDivergedError' do
          expect { update_service.execute }.not_to raise_error
        end
      end

      context 'when start_branch is not provided' do
        let(:branch_name) { forked_project.default_branch }
        let(:last_commit_sha) { Gitlab::Git::Commit.last_for_path(forked_project.repository, forked_project.default_branch, file_path).sha }
        let(:commit_params) do
          {
            file_path: file_path,
            commit_message: "Update File",
            file_content: new_contents,
            file_content_encoding: "text",
            last_commit_sha: last_commit_sha,
            start_project: forked_project,
            branch_name: branch_name
          }
        end

        it 'does not raise ForkDivergedError' do
          expect { update_service.execute }.not_to raise_error
        end
      end

      context 'when both fork and upstream have the same commit' do
        let(:last_commit_sha) { Gitlab::Git::Commit.last_for_path(forked_project.repository, forked_project.default_branch, file_path).sha }

        it 'does not raise ForkDivergedError when commits match' do
          results = update_service.execute

          expect(results[:status]).to eq(:success)
        end

        it 'compares fork and upstream commits' do
          # Verify that both commits are fetched and compared
          allow(forked_project.repository).to receive(:commit).and_call_original
          allow(target_project.repository).to receive(:commit).and_call_original

          update_service.execute

          expect(forked_project.repository).to have_received(:commit).with(start_branch).at_least(:once)
          expect(target_project.repository).to have_received(:commit).with(start_branch).at_least(:once)
        end
      end

      context 'when fork commit exists but upstream commit does not' do
        before do
          # Create a branch only in the fork
          forked_project.repository.create_branch('fork-exclusive-branch', forked_project.default_branch)
        end

        let(:branch_name) { 'new-branch-from-fork-exclusive' }
        let(:commit_params) do
          {
            file_path: file_path,
            commit_message: "Update File",
            file_content: new_contents,
            file_content_encoding: "text",
            last_commit_sha: last_commit_sha,
            start_project: forked_project,
            start_branch: 'fork-exclusive-branch',
            branch_name: branch_name,
            target_project: target_project
          }
        end

        it 'does not raise ForkDivergedError when upstream commit is nil' do
          results = update_service.execute

          expect(results[:status]).to eq(:success)
        end
      end
    end
  end

  describe 'fork divergence behavior' do
    include ProjectForksHelper

    let(:forked_project) { fork_project(project, user, repository: true) }
    let(:target_project) { project }
    let(:commit_params) do
      {
        file_path: file_path,
        commit_message: "Update File",
        file_content: new_contents,
        file_content_encoding: "text",
        start_project: forked_project,
        start_branch: start_branch,
        branch_name: branch_name,
        target_project: target_project
      }
    end

    subject(:update_service) { described_class.new(forked_project, user, commit_params) }

    before do
      forked_project.add_maintainer(user)
    end

    describe 'integration with ForkDivergenceChecker' do
      context 'when fork has diverged from upstream' do
        it 'raises ForkDivergedError without rescuing it' do
          allow_next_instance_of(Files::ForkDivergenceChecker) do |instance|
            allow(instance).to receive_messages(diverged?: true, editing_existing_branch?: true)
          end

          expect { update_service.execute }
            .to raise_error(
              Files::BaseService::ForkDivergedError,
              "Can't edit this file. The fork and upstream project have diverged. Edit the file on the fork."
            )
        end
      end

      context 'when fork has not diverged from upstream' do
        it 'calls ForkDivergenceChecker#diverged? and proceeds with file update' do
          expect_next_instance_of(Files::ForkDivergenceChecker) do |instance|
            expect(instance).to receive(:diverged?).and_call_original
          end

          results = update_service.execute

          expect(results[:status]).to eq(:success)
        end
      end

      context 'when target_project is not provided' do
        let(:commit_params) do
          {
            file_path: file_path,
            commit_message: "Update File",
            file_content: new_contents,
            file_content_encoding: "text",
            start_project: forked_project,
            start_branch: start_branch,
            branch_name: branch_name
          }
        end

        it 'calls ForkDivergenceChecker#diverged? but skips divergence check due to missing target_project' do
          expect_next_instance_of(Files::ForkDivergenceChecker) do |instance|
            expect(instance).to receive(:diverged?).and_call_original
          end

          expect { update_service.execute }.not_to raise_error
        end
      end
    end

    describe '#handle_fork_divergence!' do
      let(:fork_divergence_checker) { instance_double(Files::ForkDivergenceChecker) }

      before do
        allow(update_service).to receive(:fork_divergence_checker).and_return(fork_divergence_checker)
      end

      context 'when fork has not diverged' do
        it 'returns early without raising error or logging' do
          allow(fork_divergence_checker).to receive(:diverged?).and_return(false)

          expect(fork_divergence_checker).not_to receive(:editing_existing_branch?)
          expect(Gitlab::AppLogger).not_to receive(:info)

          expect { update_service.execute }.not_to raise_error
        end
      end

      context 'when fork has diverged and editing existing branch' do
        it 'raises ForkDivergedError' do
          allow(fork_divergence_checker).to receive_messages(diverged?: true, editing_existing_branch?: true)

          expect { update_service.execute }
            .to raise_error(
              Files::BaseService::ForkDivergedError,
              "Can't edit this file. The fork and upstream project have diverged. Edit the file on the fork."
            )
        end
      end

      context 'when fork has diverged but creating new branch' do
        let(:branch_name) { 'new-branch-from-diverged-fork' }
        let(:fork_commit) { instance_double(Gitlab::Git::Commit, sha: 'fork_sha_123') }
        let(:upstream_commit) { instance_double(Gitlab::Git::Commit, sha: 'upstream_sha_456') }

        before do
          allow(fork_divergence_checker).to receive_messages(
            diverged?: true,
            editing_existing_branch?: false,
            fork_commit: fork_commit,
            upstream_commit: upstream_commit
          )
        end

        it 'logs fork divergence information and proceeds' do
          expect(Gitlab::AppLogger).to receive(:info).with(
            message: 'Creating new branch from diverged fork',
            project_id: forked_project.id,
            target_project_id: target_project.id,
            start_branch: start_branch,
            new_branch: branch_name,
            fork_sha: 'fork_sha_123',
            upstream_sha: 'upstream_sha_456',
            user_id: user.id
          )

          results = update_service.execute

          expect(results[:status]).to eq(:success)
        end
      end
    end

    describe '#log_fork_divergence_with_new_branch' do
      let(:branch_name) { 'new-branch-from-diverged-fork' }
      let(:fork_divergence_checker) { instance_double(Files::ForkDivergenceChecker) }

      before do
        allow(update_service).to receive(:fork_divergence_checker).and_return(fork_divergence_checker)
        allow(fork_divergence_checker).to receive_messages(diverged?: true, editing_existing_branch?: false)
      end

      context 'when fork_commit and upstream_commit exist' do
        let(:fork_commit) { instance_double(Gitlab::Git::Commit, sha: 'fork_sha_abc') }
        let(:upstream_commit) { instance_double(Gitlab::Git::Commit, sha: 'upstream_sha_def') }

        before do
          allow(fork_divergence_checker).to receive_messages(
            fork_commit: fork_commit,
            upstream_commit: upstream_commit
          )
        end

        it 'logs all information including commit SHAs' do
          expect(Gitlab::AppLogger).to receive(:info).with(
            message: 'Creating new branch from diverged fork',
            project_id: forked_project.id,
            target_project_id: target_project.id,
            start_branch: start_branch,
            new_branch: branch_name,
            fork_sha: 'fork_sha_abc',
            upstream_sha: 'upstream_sha_def',
            user_id: user.id
          )

          update_service.execute
        end
      end

      context 'when fork_commit is nil' do
        let(:upstream_commit) { instance_double(Gitlab::Git::Commit, sha: 'upstream_sha_xyz') }

        before do
          allow(fork_divergence_checker).to receive_messages(
            fork_commit: nil,
            upstream_commit: upstream_commit
          )
        end

        it 'logs with nil fork_sha' do
          expect(Gitlab::AppLogger).to receive(:info).with(
            message: 'Creating new branch from diverged fork',
            project_id: forked_project.id,
            target_project_id: target_project.id,
            start_branch: start_branch,
            new_branch: branch_name,
            fork_sha: nil,
            upstream_sha: 'upstream_sha_xyz',
            user_id: user.id
          )

          update_service.execute
        end

        it 'handles safe navigation when fork_commit is nil' do
          expect(fork_divergence_checker.fork_commit&.sha).to be_nil

          update_service.execute
        end
      end

      context 'when upstream_commit is nil' do
        let(:fork_commit) { instance_double(Gitlab::Git::Commit, sha: 'fork_sha_123') }

        before do
          allow(fork_divergence_checker).to receive_messages(
            fork_commit: fork_commit,
            upstream_commit: nil
          )
        end

        it 'logs with nil upstream_sha' do
          expect(Gitlab::AppLogger).to receive(:info).with(
            message: 'Creating new branch from diverged fork',
            project_id: forked_project.id,
            target_project_id: target_project.id,
            start_branch: start_branch,
            new_branch: branch_name,
            fork_sha: 'fork_sha_123',
            upstream_sha: nil,
            user_id: user.id
          )

          update_service.execute
        end
      end

      context 'when both fork_commit and upstream_commit are nil' do
        before do
          allow(fork_divergence_checker).to receive_messages(
            fork_commit: nil,
            upstream_commit: nil
          )
        end

        it 'logs with both fork_sha and upstream_sha as nil' do
          expect(Gitlab::AppLogger).to receive(:info).with(
            message: 'Creating new branch from diverged fork',
            project_id: forked_project.id,
            target_project_id: target_project.id,
            start_branch: start_branch,
            new_branch: branch_name,
            fork_sha: nil,
            upstream_sha: nil,
            user_id: user.id
          )

          update_service.execute
        end
      end
    end
  end
end
