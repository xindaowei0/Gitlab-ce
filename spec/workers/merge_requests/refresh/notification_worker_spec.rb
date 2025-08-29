# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequests::Refresh::NotificationWorker, feature_category: :code_review_workflow do
  include AfterNextHelpers

  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:user) { create(:user) }

  let(:worker) { described_class.new }
  let(:oldrev) { TestEnv::BRANCH_SHA['flatten-dir'] }
  let(:newrev) { TestEnv::BRANCH_SHA['improve/awesome'] }
  let(:ref) { 'refs/heads/master' }

  before_all do
    project.add_developer(user)
  end

  it_behaves_like 'an idempotent worker' do
    let(:job_args) { [project.id, user.id, oldrev, newrev, ref] }
  end

  describe 'worker configuration' do
    it 'has the correct feature category' do
      expect(described_class.get_feature_category).to eq(:code_review_workflow)
    end

    it 'has the correct urgency' do
      expect(described_class.get_urgency).to eq(:low)
    end

    it 'has the correct resource boundary' do
      expect(described_class.get_worker_resource_boundary).to eq(:cpu)
    end

    it 'has the correct weight' do
      expect(described_class.get_weight).to eq(2)
    end

    it 'is configured as idempotent' do
      expect(described_class.idempotent?).to be_truthy
    end

    it 'has deduplication configured' do
      expect(described_class.get_deduplicate_strategy).to eq(:until_executed)
    end
  end

  describe '#perform' do
    it 'calls MergeRequests::Refresh::NotificationService#execute' do
      expect_next(MergeRequests::Refresh::NotificationService, project: project, current_user: user)
        .to receive(:execute).with(oldrev, newrev, ref)

      worker.perform(project.id, user.id, oldrev, newrev, ref)
    end

    it 'creates the service with correct parameters' do
      service_double = instance_double(MergeRequests::Refresh::NotificationService)
      expect(MergeRequests::Refresh::NotificationService)
        .to receive(:new)
        .with(project: project, current_user: user)
        .and_return(service_double)
      expect(service_double).to receive(:execute).with(oldrev, newrev, ref)

      worker.perform(project.id, user.id, oldrev, newrev, ref)
    end

    context 'with a non-existing project' do
      it 'does nothing when project does not exist' do
        expect(MergeRequests::Refresh::NotificationService).not_to receive(:new)

        worker.perform(non_existing_record_id, user.id, oldrev, newrev, ref)
      end

      it 'does not raise an exception' do
        expect { worker.perform(non_existing_record_id, user.id, oldrev, newrev, ref) }
          .not_to raise_exception
      end
    end

    context 'with a non-existing user' do
      it 'does nothing when user does not exist' do
        expect(MergeRequests::Refresh::NotificationService).not_to receive(:new)

        worker.perform(project.id, non_existing_record_id, oldrev, newrev, ref)
      end

      it 'does not raise an exception' do
        expect { worker.perform(project.id, non_existing_record_id, oldrev, newrev, ref) }
          .not_to raise_exception
      end
    end

    context 'when both project and user do not exist' do
      it 'does nothing' do
        expect(MergeRequests::Refresh::NotificationService).not_to receive(:new)

        worker.perform(non_existing_record_id, non_existing_record_id, oldrev, newrev, ref)
      end

      it 'does not raise an exception' do
        expect { worker.perform(non_existing_record_id, non_existing_record_id, oldrev, newrev, ref) }
          .not_to raise_exception
      end
    end

    context 'when project exists but user does not' do
      it 'returns early without calling the service' do
        expect(MergeRequests::Refresh::NotificationService).not_to receive(:new)

        worker.perform(project.id, non_existing_record_id, oldrev, newrev, ref)
      end
    end

    context 'when user exists but project does not' do
      it 'returns early without calling the service' do
        expect(MergeRequests::Refresh::NotificationService).not_to receive(:new)

        worker.perform(non_existing_record_id, user.id, oldrev, newrev, ref)
      end
    end

    context 'with valid git references' do
      it 'passes through the git references correctly' do
        custom_oldrev = 'abc123'
        custom_newrev = 'def456'
        custom_ref = 'refs/heads/feature'

        expect_next(MergeRequests::Refresh::NotificationService, project: project, current_user: user)
          .to receive(:execute).with(custom_oldrev, custom_newrev, custom_ref)

        worker.perform(project.id, user.id, custom_oldrev, custom_newrev, custom_ref)
      end
    end
  end
end
