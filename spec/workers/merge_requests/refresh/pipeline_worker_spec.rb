# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequests::Refresh::PipelineWorker, feature_category: :code_review_workflow do
  describe '#perform' do
    let_it_be(:project) { create(:project, :repository) }
    let_it_be(:user) { create(:user) }
    let(:worker) { described_class.new }
    let(:oldrev) { 'old_sha' }
    let(:newrev) { 'new_sha' }
    let(:ref) { 'refs/heads/master' }

    subject { worker.perform(project.id, user.id, oldrev, newrev, ref) }

    before do
      project.add_developer(user)
    end

    context 'when all objects exist' do
      it 'calls the pipeline service' do
        service_instance = instance_double('MergeRequests::Refresh::PipelineService')

        expect(MergeRequests::Refresh::PipelineService)
          .to receive(:new)
          .with(project: project, current_user: user)
          .and_return(service_instance)

        expect(service_instance)
          .to receive(:execute)
          .with(oldrev, newrev, ref)

        subject
      end
    end

    shared_examples 'when object does not exist' do
      it 'does not call the pipeline service' do
        expect(MergeRequests::Refresh::PipelineService).not_to receive(:new)

        expect { subject }.not_to raise_exception
      end
    end

    context 'when the project does not exist' do
      subject { worker.perform(-1, user.id, oldrev, newrev, ref) }

      it_behaves_like 'when object does not exist'
    end

    context 'when the user does not exist' do
      subject { worker.perform(project.id, -1, oldrev, newrev, ref) }

      it_behaves_like 'when object does not exist'
    end

    context 'when project is destroyed' do
      before do
        project.destroy!
      end

      it_behaves_like 'when object does not exist'
    end

    context 'when user is destroyed' do
      before do
        user.destroy!
      end

      it_behaves_like 'when object does not exist'
    end

    context 'when project exists but user has no access' do
      let(:unauthorized_user) { create(:user) }

      subject { worker.perform(project.id, unauthorized_user.id, oldrev, newrev, ref) }

      it 'does not call the pipeline service' do
        expect(MergeRequests::Refresh::PipelineService).not_to receive(:new)

        subject
      end
    end

    describe 'worker configuration' do
      it 'is idempotent' do
        expect(described_class).to be_idempotent
      end

      it 'has correct feature category' do
        expect(described_class.get_feature_category).to eq(:code_review_workflow)
      end

      it 'has low urgency' do
        expect(described_class.get_urgency).to eq(:low)
      end

      it 'has cpu resource boundary' do
        expect(described_class.get_worker_resource_boundary).to eq(:cpu)
      end

      it 'has weight of 2' do
        expect(described_class.get_weight).to eq(2)
      end

      it 'has sticky data consistency' do
        expect(described_class.get_data_consistency).to eq(:sticky)
      end

      it 'deduplicates until executed' do
        expect(described_class.get_deduplicate_strategy).to eq(:until_executed)
      end

      it 'defers on database health signal' do
        expect(described_class.database_health_check_attrs).to include(
          gitlab_schema: :gitlab_main,
          delay_by: 10.seconds
        )
      end
    end

    describe 'error handling in service' do
      context 'when pipeline service raises an error' do
        before do
          allow_next_instance_of(MergeRequests::Refresh::PipelineService) do |service|
            allow(service).to receive(:execute).and_raise(StandardError, 'Pipeline creation failed')
          end
        end

        it 'allows the error to propagate' do
          expect { subject }.to raise_error(StandardError, 'Pipeline creation failed')
        end
      end
    end

    describe 'integration with Sidekiq' do
      it 'can be enqueued' do
        expect {
          described_class.perform_async(project.id, user.id, oldrev, newrev, ref)
        }.to change(described_class.jobs, :size).by(1)
      end

      it 'processes the job correctly when enqueued' do
        expect_next_instance_of(MergeRequests::Refresh::PipelineService) do |service|
          expect(service).to receive(:execute).with(oldrev, newrev, ref)
        end

        described_class.perform_async(project.id, user.id, oldrev, newrev, ref)
        described_class.drain
      end
    end

    describe 'real-world scenarios' do
      let(:source_branch) { 'feature' }
      let(:target_branch) { 'master' }
      let!(:merge_request) do
        create(:merge_request,
          source_project: project,
          target_project: project,
          source_branch: source_branch,
          target_branch: target_branch
        )
      end

      let(:real_ref) { "refs/heads/#{source_branch}" }
      let(:real_oldrev) { project.repository.commit('master').id }
      let(:real_newrev) { project.repository.commit('master').id }

      before do
        # Create actual branches in the repository
        project.repository.create_branch(source_branch, 'master') if project.repository.branch_exists?('master')
      end

      it 'processes real merge request pipeline updates' do
        expect_next_instance_of(MergeRequests::Refresh::PipelineService) do |service|
          expect(service).to receive(:execute).with(real_oldrev, real_newrev, real_ref)
        end

        worker.perform(project.id, user.id, real_oldrev, real_newrev, real_ref)
      end
    end

    describe 'deprecation notice' do
      it 'includes deprecation comment in worker' do
        worker_file = File.read(Rails.root.join('app/workers/merge_requests/refresh/pipeline_worker.rb'))
        expect(worker_file).to include('NOTE: This worker will be deprecated once we switch to using events')
      end
    end
  end
end
