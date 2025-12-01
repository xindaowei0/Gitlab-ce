# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ConfirmationsController, :with_current_organization, type: :request, feature_category: :system_access do
  describe '#show' do
    let_it_be_with_reload(:user) { create(:user, :unconfirmed) }
    let(:expected_context) do
      { 'meta.caller_id' => 'ConfirmationsController#show',
        'meta.user' => user.username }
    end

    let(:confirmation_token) do
      # not protected in confirmable module, but marked as protected in ee/models/ee/user.rb
      user.send(:send_confirmation_instructions)
      user.instance_variable_get(:@raw_confirmation_token)
    end

    subject(:perform_request) do
      get user_confirmation_path, params: { confirmation_token: confirmation_token }
    end

    before do
      allow(Gitlab::AppLogger).to receive(:info)
    end

    include_examples 'set_current_context'

    it 'confirms the user' do
      expect { perform_request }.to change { user.reload.confirmed? }.from(false).to(true)

      # use a regexp to ignore query params and anchor
      expect(response).to redirect_to(Regexp.new(new_user_session_path))
      expect(flash[:notice]).to include('Your email address has been successfully confirmed')
    end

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

    context 'with blank confirmation_token' do
      let(:confirmation_token) { '' }

      it 'displays error message' do
        perform_request

        expect(response).to be_ok
        expect(response.body).to include(%r{Confirmation token.*be blank})
      end
    end

    context 'with email confirmation' do
      let_it_be(:email) { create(:email, user: user) }

      let(:confirmation_token) do
        email.send_confirmation_instructions
        email.instance_variable_get(:@raw_confirmation_token)
      end

      subject(:perform_request) do
        get email_confirmation_path, params: { confirmation_token: confirmation_token }
      end

      it 'confirms email' do
        expect { perform_request }.to change { email.reload.confirmed? }.from(false).to(true)

        # use a regexp to ignore query params and anchor
        expect(response).to redirect_to(Regexp.new(new_user_session_path))
        expect(flash[:notice]).to include('Your email address has been successfully confirmed')
      end
    end
  end
end
