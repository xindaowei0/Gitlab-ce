# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Profiles::PasskeysController, feature_category: :system_access do
  let_it_be_with_reload(:user) { create(:user, :with_namespace) }

  before do
    sign_in(user)

    allow(described_class).to receive(:current_user).and_return(user)
  end

  shared_examples 'user must enter a valid current password' do
    let(:error_message) { { message: _('You must provide a valid current password.') } }

    it 'requires the current password' do
      bad

      error = assigns[:error]
      expect(error).to eq(error_message)
      expect(response).to render_template(:new)
    end

    it "validates password attempts" do
      expect { bad }.to change { user.failed_attempts }.from(0).to(1)
      expect { go }.not_to change { user.failed_attempts }
    end

    context 'when user authenticates with an external service' do
      before do
        allow(user).to receive(:password_automatically_set?).and_return(true)
      end

      it 'does not require the current password' do
        bad

        expect(assigns[:error]).not_to eq(error_message)
      end
    end

    context 'when password authentication is disabled' do
      before do
        stub_application_setting(password_authentication_enabled_for_web: false)
      end

      it 'does not require the current password' do
        bad

        expect(assigns[:error]).not_to eq(error_message)
      end
    end

    context 'when the user is an LDAP user' do
      before do
        allow(user).to receive(:ldap_user?).and_return(true)
      end

      it 'does not require the current password' do
        bad

        expect(assigns[:error]).not_to eq(error_message)
      end
    end
  end

  shared_examples 'page is found' do
    it 'returns a 200 status code' do
      expect(response).to have_gitlab_http_status(:ok)
    end
  end

  shared_examples 'page has no content' do
    it 'returns a 200 status code' do
      expect(response).to have_gitlab_http_status(:no_content)
    end
  end

  shared_examples 'page is not found' do
    it 'has correct status' do
      expect(response).to have_gitlab_http_status(:not_found)
    end
  end

  context 'when passkeys flag is off' do
    before do
      stub_feature_flags(passkeys: false)
    end

    describe 'GET new' do
      before do
        get new_profile_passkey_path
      end

      it_behaves_like 'page is not found'
    end

    describe 'POST create' do
      before do
        post profile_passkeys_path
      end

      it_behaves_like 'page is not found'
    end

    describe 'DELETE destroy' do
      before do
        delete profile_passkey_path(1)
      end

      it_behaves_like 'page is not found'
    end
  end

  context 'when passkeys flag is on' do
    describe 'GET new' do
      before do
        get new_profile_passkey_path
      end

      it_behaves_like 'page is found'
    end

    describe 'POST create' do
      let(:client) { WebAuthn::FakeClient.new('http://localhost', encoding: :base64) } # Matches config.encoding
      let(:credential) { create_credential(client: client, rp_id: request.host) }

      let(:params) do
        { device_registration: { name: '1Password', device_response: device_response }, current_password: 'fake' }
      end

      let(:params_with_password) do
        { device_registration: { name: 'LastPass', device_response: device_response }, current_password: user.password }
      end

      before do
        allow_next_instance_of(Profiles::PasskeysController) do |instance|
          allow(instance).to receive(:session).and_return({
            challenge: challenge
          })
        end
      end

      def bad
        post profile_passkeys_path, params: params
      end

      def go
        post profile_passkeys_path, params: params_with_password
      end

      def challenge
        @_challenge ||= begin
          options_for_create = WebAuthn::Credential.options_for_create(
            user: {
              id: user.webauthn_xid,
              name: user.username,
              display_name: user.name
            },
            exclude: user.get_all_webauthn_credential_ids,
            authenticator_selection: {
              user_verification: 'required',
              resident_key: 'required'
            },
            rp: { name: 'GitLab' },
            extensions: { credProps: true }
          )
          options_for_create.challenge
        end
      end

      def device_response
        client.create(challenge: challenge).to_json # rubocop:disable Rails/SaveBang -- .create is a FakeClient method
      end

      context "when valid password is given" do
        it "registers and redirects back to the 2FA profile page" do
          count = user.passkeys.count

          go

          expect(user.passkeys.count).to be(count + 1)
          expect(response).to redirect_to(profile_two_factor_auth_path)
          expect(flash[:notice]).to match(
            /Passkey added successfully! Next time you sign in, select the sign-in with passkey option./
          )
        end
      end

      context "when valid password is not valid" do
        it "renders the passkeys#new page" do
          bad

          expect(user.failed_attempts).to be(1)
          expect(response).not_to redirect_to(profile_two_factor_auth_path)
          expect(response).to render_template(:new)
        end
      end
    end

    describe 'DELETE destroy', :aggregate_failures do
      let_it_be_with_reload(:user) { create(:user, :with_namespace, :with_passkey) }

      let(:passkey) { user.passkeys.first }
      let(:passkey_id) { passkey.id }
      let(:current_password) { user.password }

      def go
        delete profile_passkey_path(passkey_id), params: { current_password: current_password }
      end

      def bad
        delete profile_passkey_path(passkey_id), params: { current_password: 'wrong' }
      end

      it_behaves_like 'user must enter a valid current password'

      context "when valid password is given" do
        it "deletes and redirects back to the 2FA profile page" do
          count = user.passkeys.count

          go

          expect(user.passkeys.count).to be(count - 1)
          expect(response).to redirect_to(profile_two_factor_auth_path)
          expect(flash[:notice]).to match(
            /Passkey has been deleted!/
          )
        end
      end

      context "when valid password is not valid" do
        it "renders the passkeys#new page" do
          bad

          expect(user.failed_attempts).to be(1)
          expect(response).to render_template(:new)
        end
      end
    end
  end
end
