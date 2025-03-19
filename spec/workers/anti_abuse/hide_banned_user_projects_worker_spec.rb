# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AntiAbuse::HideBannedUserProjectsWorker, feature_category: :instance_resiliency do
  let(:worker) { described_class.new }

  describe '#perform' do
    let_it_be(:user) { create(:user, :with_namespace) }
    let_it_be(:visible_project) { create(:project, owners: user) }
    let_it_be(:hidden_project) { create(:project, :hidden, owners: user) }
    let_it_be(:active_owner_project) { create(:project, owners: user) }

    shared_examples 'does not hide projects' do |non_existing_user: false|
      specify :aggregate_failures do
        user_id = non_existing_user ? non_existing_record_id : user.id

        expect { worker.perform(user_id) }.to not_change { visible_project.reload.updated_at }
          .and not_change { hidden_project.reload.updated_at }
          .and not_change { active_owner_project.reload.updated_at }

        expect(visible_project).not_to be_hidden
        expect(hidden_project).to be_hidden
        expect(active_owner_project).not_to be_hidden
      end
    end

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { user.id }
    end

    context 'when the user is not found' do
      it_behaves_like 'does not hide projects', non_existing_user: true
    end

    context 'when the user is not banned' do
      it_behaves_like 'does not hide projects'
    end

    context 'when the user is banned' do
      # The factory adds two owners so we need to make sure they are all banned
      before_all do
        visible_project.owners.each { |o| o.ban! if o.active? }
        hidden_project.owners.each { |o| o.ban! if o.active? }
      end

      it 'hides all non-hidden projects owned exclusively by banned users' do
        expect { worker.perform(user.id) }.to change { visible_project.reload.hidden }.from(false).to(true)
          .and not_change { hidden_project.reload.updated_at }
          .and not_change { active_owner_project.reload.updated_at }

        expect(hidden_project).to be_hidden
        expect(active_owner_project).not_to be_hidden
      end

      context 'when the feature flag is disabled' do
        before do
          stub_feature_flags(hide_banned_user_projects_worker: false)
        end

        it_behaves_like 'does not hide projects'
      end
    end
  end
end
