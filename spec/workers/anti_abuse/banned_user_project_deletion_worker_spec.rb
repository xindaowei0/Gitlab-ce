# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AntiAbuse::BannedUserProjectDeletionWorker, feature_category: :instance_resiliency do
  let(:worker) { described_class.new }
  let(:admin_bot) { Users::Internal.admin_bot }
  let_it_be_with_reload(:user) { create(:user, :banned) }
  let_it_be_with_reload(:project) { create(:project, creator: user, owners: user) }
  let(:project_id) { project.id }

  describe '#perform' do
    subject(:perform) { worker.perform(project_id) }

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { project_id }
    end

    it 'calls Projects::DestroyService' do
      destroy_service = instance_double(Projects::DestroyService)
      expect(Projects::DestroyService).to receive(:new).with(project, admin_bot).and_return(destroy_service)
      expect(destroy_service).to receive(:async_execute)

      worker.perform(project_id)
    end

    shared_examples 'does not destroy the project' do
      specify do
        expect(Projects::DestroyService).not_to receive(:new)

        perform
      end
    end

    context 'when the feature flag is disabled' do
      before do
        stub_feature_flags(delete_banned_user_projects: false)
      end

      it_behaves_like 'does not destroy the project'
    end

    context 'when the project does not exist' do
      let(:project_id) { non_existing_record_id }

      it_behaves_like 'does not destroy the project'
    end

    context 'when the project is pending deletion' do
      before_all do
        project.update!(pending_delete: true)
      end

      it_behaves_like 'does not destroy the project'
    end

    context 'when the project creator is not banned' do
      before_all do
        user.unban!
      end

      it_behaves_like 'does not destroy the project'
    end

    context 'when the project creator is not an owner' do
      before_all do
        project.add_maintainer(user)
      end

      it_behaves_like 'does not destroy the project'
    end
  end
end
