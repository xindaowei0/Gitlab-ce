# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::CompositeIdentityEnforcer, :request_store, feature_category: :system_access do
  let_it_be(:service_account_username) { 'duo' }
  let_it_be(:service_account) { create(:service_account, username: service_account_username) }
  let_it_be(:user) { create(:user) }
  let_it_be(:token_scopes) { [:api, :"user:#{user.id}"] }
  let_it_be(:oauth_access_token) { create(:oauth_access_token, user: service_account, scopes: token_scopes) }

  describe '.ensure_if_required' do
    subject(:enforce) { described_class.ensure_if_required(oauth_access_token) }

    context 'when user scope is required for the token' do
      it 'sets the delegating user' do
        enforce

        expect(::Gitlab::SafeRequestStore[described_class::REQUEST_STORE_KEY]).to eql(user)
      end

      context 'when user scope is missing from the token' do
        let_it_be(:token_scopes) { [:api] }
        let_it_be(:oauth_access_token) { create(:oauth_access_token, user: service_account, scopes: token_scopes) }

        it 'raises an exception' do
          expect { enforce }.to raise_error(::Gitlab::Auth::UnauthorizedError)
        end
      end
    end

    context 'when user scope is not required for the token' do
      let_it_be(:service_account_username) { 'not-duo' }
      let_it_be(:service_account) { create(:service_account, username: service_account_username) }
      let_it_be(:oauth_access_token) { create(:oauth_access_token, user: service_account, scopes: token_scopes) }

      it 'does not set the delegating user' do
        expect { enforce }.not_to(
          change { ::Gitlab::SafeRequestStore[described_class::REQUEST_STORE_KEY] }.from(nil))
      end
    end
  end

  describe '.delegating_user' do
    subject(:delegating_user) { described_class.delegating_user }

    context 'when user is set in RequestStore' do
      before do
        ::Gitlab::SafeRequestStore[described_class::REQUEST_STORE_KEY] = user
      end

      it { is_expected.to eq(user) }
    end

    context 'when user is not set in RequestStore' do
      it { is_expected.to be_nil }
    end
  end
end
