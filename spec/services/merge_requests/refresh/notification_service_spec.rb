# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequests::Refresh::NotificationService, feature_category: :code_review_workflow do
  include ProjectForksHelper
  include UserHelpers

  let(:project) { create(:project, :repository) }
  let(:user) { create(:user) }
  let(:service) { described_class.new(project: project, current_user: user) }

  describe '#execute' do
    let(:oldrev) { TestEnv::BRANCH_SHA['improve/awesome'] }
    let(:newrev) { TestEnv::BRANCH_SHA['master'] }
    let(:ref) { 'refs/heads/master' }

    let!(:merge_request) do
      create(
        :merge_request,
        source_project: project,
        source_branch: 'master',
        target_branch: 'feature',
        target_project: project
      )
    end

    let!(:another_merge_request) do
      create(
        :merge_request,
        source_project: project,
        source_branch: 'master',
        target_branch: 'test',
        target_project: project
      )
    end

    let!(:build_failed_todo) do
      create(
        :todo,
        :build_failed,
        user: user,
        project: project,
        target: merge_request,
        author: user
      )
    end

    before do
      project.add_developer(user)
    end

    it 'creates a push object and calls notify' do
      expect(Gitlab::Git::Push).to receive(:new).with(project, oldrev, newrev, ref).and_call_original
      expect(service).to receive(:notify)

      service.execute(oldrev, newrev, ref)
    end

    describe 'notification behaviors' do
      it 'outdates MR suggestions' do
        expect_next_instance_of(Suggestions::OutdateService) do |outdate_service|
          expect(outdate_service).to receive(:execute).with(merge_request).and_call_original
          expect(outdate_service).to receive(:execute).with(another_merge_request).and_call_original
        end

        service.execute(oldrev, newrev, ref)
      end

      it 'marks pending todos as done' do
        expect(build_failed_todo.reload).to be_pending

        service.execute(oldrev, newrev, ref)

        expect(build_failed_todo.reload).to be_done
      end

      it 'calls the merge request activity counter' do
        expect(Gitlab::UsageDataCounters::MergeRequestActivityUniqueCounter)
          .to receive(:track_mr_including_ci_config)
          .with(user: merge_request.author, merge_request: merge_request)

        expect(Gitlab::UsageDataCounters::MergeRequestActivityUniqueCounter)
          .to receive(:track_mr_including_ci_config)
          .with(user: another_merge_request.author, merge_request: another_merge_request)

        service.execute(oldrev, newrev, ref)
      end

      it 'calls notify_about_push for each merge request' do
        expect(service).to receive(:notify_about_push).with(merge_request)
        expect(service).to receive(:notify_about_push).with(another_merge_request)

        service.execute(oldrev, newrev, ref)
      end
    end

    describe 'branch presence changes' do
      context 'when branch is added' do
        let(:blank_sha) { Gitlab::Git::SHA1_BLANK_SHA }

        it 'adds system note about branch restoration' do
          expect do
            service.execute(blank_sha, newrev, ref)
          end.to change { merge_request.reload.notes.count }.by(1)

          note = merge_request.notes.last
          expect(note.note).to include('restored source branch')
        end
      end

      context 'when branch is removed' do
        let(:blank_sha) { Gitlab::Git::SHA1_BLANK_SHA }

        it 'adds system note about branch deletion' do
          expect do
            service.execute(newrev, blank_sha, ref)
          end.to change { merge_request.reload.notes.count }.by(1)

          note = merge_request.notes.last
          expect(note.note).to include('deleted source branch')
        end
      end
    end

    describe 'push notifications' do
      let(:notification_service) { instance_double(NotificationService) }

      before do
        allow(NotificationService).to receive(:new) { notification_service }
      end

      context 'when there are new commits' do
        it 'adds system notes about commits and sends notifications' do
          expect(SystemNoteService).to receive(:add_commits).twice
          expect(notification_service).to receive(:push_to_merge_request).twice

          service.execute(oldrev, newrev, ref)
        end
      end

      context 'when there are no commits' do
        let(:oldrev) { newrev }

        it 'does not add system notes or send notifications' do
          expect(SystemNoteService).not_to receive(:add_commits)
          expect(notification_service).not_to receive(:push_to_merge_request)

          service.execute(oldrev, newrev, ref)
        end
      end

      context 'when branch is removed' do
        let(:blank_sha) { Gitlab::Git::SHA1_BLANK_SHA }

        it 'does not add commit notes or send push notifications' do
          expect(SystemNoteService).not_to receive(:add_commits)
          expect(notification_service).not_to receive(:push_to_merge_request)

          service.execute(newrev, blank_sha, ref)
        end
      end
    end

    describe '#find_new_commits' do
      context 'when branch is added' do
        let(:blank_sha) { Gitlab::Git::SHA1_BLANK_SHA }

        it 'finds commits between common ref and new rev' do
          expect(project.repository).to receive(:merge_base).and_return('common_ref')
          expect(project.repository).to receive(:commits_between).with('common_ref', newrev)

          service.execute(blank_sha, newrev, ref)
        end
      end

      context 'when branch is removed' do
        let(:blank_sha) { Gitlab::Git::SHA1_BLANK_SHA }

        it 'sets commits to empty array' do
          service.execute(newrev, blank_sha, ref)

          expect(service.instance_variable_get(:@commits)).to eq([])
        end
      end

      context 'when branch is updated' do
        it 'finds commits between old and new rev' do
          expect(project.repository).to receive(:commits_between).with(oldrev, newrev)

          service.execute(oldrev, newrev, ref)
        end
      end
    end
  end
end
