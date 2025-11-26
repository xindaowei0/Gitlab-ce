# frozen_string_literal: true

require 'spec_helper'

RSpec.describe UnlocksController, :with_current_organization, :with_organization_url_helpers, feature_category: :system_access do
  let(:user) { create(:user) }

  let(:fake_token) { 'abcdef' }

  before do
    allow(Devise.token_generator).to receive(:generate).and_call_original
    allow(Devise.token_generator).to receive(:generate).with(User, :unlock_token).and_return(
      [fake_token, fake_token]
    )

    allow(Devise.token_generator).to receive(:digest).and_call_original
    allow(Devise.token_generator).to receive(:digest).with(User, :unlock_token, fake_token).and_return(
      fake_token
    )

    user.lock_access!
  end

  describe "GET /o/:organization_path/resource/unlock?unlock_token=abcdef" do
    let(:organization) { create(:organization) }
    let(:user) { create(:user, organization: organization) }

    before do
      stub_current_organization(organization)
    end

    it 'unlocks the user' do
      expect do
        get organization_user_unlock_path(user.organization, unlock_token: fake_token)
      end.to change { user.reload.access_locked? }.from(true).to(false)

      expect(response).to be_redirect
    end

    it 'does not unlock the user with incorrect access token' do
      expect do
        get organization_user_unlock_path(user.organization, unlock_token: 'defghi')
      end.not_to change { user.reload.access_locked? }

      expect(response).to be_ok
      expect(response.body).to include(%r{Unlock token(.*)invalid})
    end

    context 'with invalid organization' do
      let(:another_organization) { create(:organization) }

      before do
        stub_current_organization(another_organization)
      end

      it 'does not unlock user with invalid organization' do
        expect do
          get organization_user_unlock_path('not-real-organization', unlock_token: fake_token)
        end.not_to change { user.reload.access_locked? }

        expect(response).to be_ok
        expect(response.body).to include('Organization is invalid')
      end
    end
  end

  describe "GET /resource/unlock?unlock_token=abcdef" do
    it 'unlocks the user' do
      expect do
        get user_unlock_path(unlock_token: fake_token)
      end.to change { user.reload.access_locked? }.from(true).to(false)

      expect(response).to be_redirect
    end

    it 'does not unlock the user with incorrect access token' do
      expect do
        get user_unlock_path(unlock_token: 'defghi')
      end.not_to change { user.reload.access_locked? }

      expect(response).to be_ok
      expect(response.body).to include(%r{Unlock token(.*)invalid})
    end
  end
end
