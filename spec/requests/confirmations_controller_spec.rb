# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ConfirmationsController, :with_current_organization, type: :request, feature_category: :system_access do
  describe '#show' do
    let_it_be_with_reload(:user) { create(:user, :unconfirmed) }
    let(:expected_context) do
      { 'meta.caller_id' => 'ConfirmationsController#show',
        'meta.user' => user.username }
    end

    subject(:perform_request) do
      get user_confirmation_path, params: { confirmation_token: user.confirmation_token }
    end

    before do
      allow(Gitlab::AppLogger).to receive(:info)
    end

    include_examples 'set_current_context'

    context 'when invalid organization is specified' do
      let(:another_organization) { create(:organization) }

      subject(:perform_request) do
        get user_confirmation_path, params: { confirmation_token: user.confirmation_token }
      end

      before do
        stub_current_organization(another_organization)
      end

      it 'displays error message' do
        perform_request

        expect(response).to be_ok
        expect(response.body).to include('Organization is invalid')
      end
    end

    context 'for secondary email confirmation' do
      let(:email) { create(:email, user: user) }

      subject(:perform_request) do
        get email_confirmation_path, params: {
          confirmation_token: email.confirmation_token,
          user_id: email.user_id
        }
      end

      it 'confirms secondary email' do
        expect { perform_request }.to change { email.reload.confirmed? }.from(false).to(true)

        # use a regexp to ignore query params and anchor
        expect(response).to redirect_to(Regexp.new(new_user_session_path))
        expect(flash[:notice]).to include('Your email address has been successfully confirmed')
      end

      context 'when given invalid user_id' do
        let(:another_user) { create(:user) }

        subject(:perform_request) do
          get email_confirmation_path, params: {
            confirmation_token: email.confirmation_token,
            user_id: another_user.id
          }
        end

        it 'does not confirm secondary email' do
          expect { perform_request }.not_to change { email.reload.confirmed? }

          expect(response).to be_ok
          expect(response.body).to include('User is invalid')
        end
      end
    end
  end
end
