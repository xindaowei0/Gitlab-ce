# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::SourceUsersController, feature_category: :importers do
  shared_examples 'it requires feature flag' do
    context 'when :improved_user_mapping is disabled' do
      it 'returns 404' do
        stub_feature_flags(improved_user_mapping: false)

        get path

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end

  shared_examples 'it requires the user to be signed in' do
    context 'when the user is not signed in' do
      it 'redirects to the login screen' do
        get path

        expect(response).to redirect_to(new_user_session_path)
        expect(flash[:notice]).to match(/To accept this invitation/)
      end
    end
  end

  let_it_be_with_reload(:source_user) { create(:import_source_user, :with_reassign_to_user, :awaiting_approval) }

  describe 'GET /accept' do
    let(:path) { accept_import_source_user_path(source_user) }

    context 'when signed in' do
      before do
        sign_in(source_user.reassign_to_user)
      end

      subject(:accept_invite) { get path }

      it { expect { accept_invite }.to change { source_user.reload.completed? }.from(false).to(true) }

      it 'redirects with a notice when accepted' do
        accept_invite

        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to match(/You have approved the reassignment/)
      end

      it 'can only be accepted by the reassign_to_user' do
        source_user.update!(reassign_to_user: create(:user))

        expect { accept_invite }.not_to change { source_user.reload.status }

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end

    it_behaves_like 'it requires feature flag'
    it_behaves_like 'it requires the user to be signed in'
  end

  describe 'GET /decline' do
    let(:path) { decline_import_source_user_path(source_user) }

    context 'when signed in' do
      before do
        sign_in(source_user.reassign_to_user)
      end

      subject(:reject_invite) { get path }

      it { expect { reject_invite }.to change { source_user.reload.rejected? }.from(false).to(true) }
      it { expect { reject_invite }.to change { source_user.reload.reassign_to_user }.from(instance_of(User)).to(nil) }

      it 'redirects with a notice' do
        reject_invite

        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to match(/You have rejected the reassignment/)
      end
    end

    it_behaves_like 'it requires feature flag'
    it_behaves_like 'it requires the user to be signed in'
  end
end
