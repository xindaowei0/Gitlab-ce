# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AntiAbuse::UnhideBannedUserProjectsWorker, feature_category: :instance_resiliency do
  let(:worker) { described_class.new }

  describe '#perform' do
    let_it_be_with_reload(:user) { create(:user, :with_namespace) }
    let_it_be(:hidden_project) { create(:project, :hidden, owners: user) }
    let_it_be(:active_owner_project) { create(:project, owners: user) }

    shared_examples 'does not unhide projects' do |non_existing_user: false|
      specify :aggregate_failures do
        user_id = non_existing_user ? non_existing_record_id : user.id

        expect { worker.perform(user_id) }.to not_change { hidden_project.reload.updated_at }
          .and not_change { active_owner_project.reload.updated_at }

        expect(hidden_project).to be_hidden
        expect(active_owner_project).not_to be_hidden
      end
    end

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { user.id }
    end

    context 'when the user is not found' do
      it_behaves_like 'does not unhide projects', non_existing_user: true
    end

    context 'when the user is banned' do
      before do
        user.ban!
      end

      it_behaves_like 'does not unhide projects'
    end

    context 'when the user is not banned' do
      it 'unhides all hidden projects owned by the banned user' do
        expect { worker.perform(user.id) }.to change { hidden_project.reload.hidden }.from(true).to(false)
          .and not_change { active_owner_project.reload.updated_at }

        expect(active_owner_project).not_to be_hidden
      end
    end
  end
end
