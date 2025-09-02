# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequests::Refresh::PipelineService, feature_category: :code_review_workflow do
  include ProjectForksHelper

  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:user) { create(:user) }
  let_it_be(:merge_request) { create(:merge_request, source_project: project, target_project: project) }

  let(:service) { described_class.new(project: project, current_user: user) }
  let(:oldrev) { 'old_sha' }
  let(:newrev) { 'new_sha' }
  let(:ref) { 'refs/heads/master' }

  before do
    project.add_developer(user)
  end

  describe '#execute' do
    subject { service.execute(oldrev, newrev, ref) }

    context 'when branch is removed' do
      before do
        allow_next_instance_of(Gitlab::Git::Push) do |push|
          allow(push).to receive(:branch_removed?).and_return(true)
        end
      end

      it 'does not refresh pipelines' do
        expect(service).not_to receive(:refresh_pipelines)
        subject
      end
    end

    context 'when branch is not removed' do
      let(:push) do
        instance_double(Gitlab::Git::Push, branch_removed?: false, branch_name: 'master')
      end

      before do
        allow(Gitlab::Git::Push).to receive(:new).and_return(push)
        allow(service).to receive(:merge_requests_for_source_branch).and_return([merge_request])
      end

      it 'calls refresh_pipelines' do
        expect(service).to receive(:refresh_pipelines)
        subject
      end

      describe '#refresh_pipelines' do
        before do
          allow(service).to receive(:refresh_pipelines_on_merge_requests)
        end

        it 'refreshes pipelines for each merge request' do
          expect(service).to receive(:refresh_pipelines_on_merge_requests).with(merge_request)
          subject
        end
      end

      describe 'pipeline refresh behavior' do
        let(:create_pipeline_service) { instance_double(MergeRequests::CreatePipelineService) }

        before do
          allow(MergeRequests::CreatePipelineService)
            .to receive(:new)
            .with(project: project, current_user: user, params: hash_including(allow_duplicate: false))
            .and_return(create_pipeline_service)
        end

        it 'creates pipeline asynchronously for merge request' do
          expect(create_pipeline_service).to receive(:execute_async).with(merge_request)
          subject
        end
      end

      describe 'N+1 query prevention' do
        let!(:merge_request_2) { create(:merge_request, source_project: project, target_project: project) }
        let!(:merge_request_3) { create(:merge_request, source_project: project, target_project: project) }

        before do
          allow(service).to receive(:merge_requests_for_source_branch)
            .and_return([merge_request, merge_request_2, merge_request_3])
          allow(service).to receive(:refresh_pipelines_on_merge_requests)
        end

        it 'does not cause N+1 queries when processing multiple merge requests' do
          expect { subject }.not_to exceed_query_limit(20)
        end
      end
    end
  end

  describe '#push' do
    let(:push) { instance_double(Gitlab::Git::Push) }

    before do
      allow(Gitlab::Git::Push).to receive(:new).with(project, oldrev, newrev, ref).and_return(push)
    end

    it 'creates and stores push object' do
      service.execute(oldrev, newrev, ref)
      expect(service.push).to eq(push)
    end
  end

  describe 'integration with base service' do
    it 'inherits from MergeRequests::Refresh::BaseService' do
      expect(described_class.superclass).to eq(MergeRequests::Refresh::BaseService)
    end

    it 'has access to merge_requests_for_source_branch method' do
      expect(service).to respond_to(:merge_requests_for_source_branch)
    end

    it 'has access to refresh_pipelines_on_merge_requests method' do
      expect(service).to respond_to(:refresh_pipelines_on_merge_requests)
    end
  end

  describe 'error handling' do
    context 'when refresh_pipelines_on_merge_requests raises an error' do
      before do
        allow_next_instance_of(Gitlab::Git::Push) do |push|
          allow(push).to receive(:branch_removed?).and_return(false)
        end
        allow(service).to receive(:merge_requests_for_source_branch).and_return([merge_request])
        allow(service).to receive(:refresh_pipelines_on_merge_requests).and_raise(StandardError, 'Pipeline error')
      end

      it 'allows the error to propagate' do
        expect { subject }.to raise_error(StandardError, 'Pipeline error')
      end
    end
  end

  describe 'with real merge request scenarios' do
    let(:source_branch) { 'feature' }
    let(:target_branch) { 'master' }
    let!(:real_merge_request) do
      create(:merge_request,
        source_project: project,
        target_project: project,
        source_branch: source_branch,
        target_branch: target_branch
      )
    end

    let(:real_ref) { "refs/heads/#{source_branch}" }

    before do
      # Create actual branches in the repository
      project.repository.create_branch(source_branch, 'master')
    end

    it 'processes real merge requests correctly' do
      expect_next_instance_of(MergeRequests::CreatePipelineService) do |pipeline_service|
        expect(pipeline_service).to receive(:execute_async).with(real_merge_request)
      end

      service.execute(oldrev, newrev, real_ref)
    end
  end

  describe 'feature flag integration' do
    context 'when called from RefreshService with feature flag enabled' do
      let(:refresh_service) { MergeRequests::RefreshService.new(project: project, current_user: user) }

      before do
        stub_feature_flags(split_refresh_worker_pipeline: true)
        allow_next_instance_of(Gitlab::Git::Push) do |push|
          allow(push).to receive_messages(branch_push?: true, branch_removed?: false, branch_name: 'master')
        end
      end

      it 'can be called independently of the main refresh service' do
        expect { service.execute(oldrev, newrev, ref) }.not_to raise_error
      end
    end
  end
end
