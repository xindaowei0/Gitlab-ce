# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::OAuth::StepUpAuthentication, feature_category: :system_access do
  using RSpec::Parameterized::TableSyntax

  let(:ommiauth_provider_config) do
    GitlabSettings::Options.new(
      name: "openid_connect",
      step_up_auth: {
        admin_mode: {
          id_token: {
            required: required_id_token_claims,
            included: included_id_token_claims
          }
        }
      }
    )
  end

  let(:auth_hash_openid_connect) do
    OmniAuth::AuthHash.new({
      provider: 'openid_connect',
      info: {
        name: 'mockuser',
        email: 'mockuser@example.com',
        image: 'mock_user_thumbnail_url'
      },
      extra: {
        raw_info: {
          info: {
            name: 'mockuser',
            email: 'mockuser@example.com',
            image: 'mock_user_thumbnail_url'
          },
          **auth_hash_openid_connect_extra_raw_info
        }
      }
    })
  end

  let(:auth_hash_openid_connect_extra_raw_info) { {} }

  describe '.config_exists?' do
    let(:auth_hash_other_provider) { OmniAuth::AuthHash.new({ provider: 'other_provider' }) }

    subject { described_class.config_exists?(oauth: oauth_auth_hash, scope: scope) }

    before do
      stub_omniauth_setting(enabled: true, providers: [ommiauth_provider_config])
    end

    where(:required_id_token_claims, :included_id_token_claims, :oauth_auth_hash, :scope, :expected_result) do
      { claim_1: 'gold' } | { claim_1: 'gold' } | ref(:auth_hash_openid_connect) | :admin_mode        | true
      { claim_1: 'gold' } | { claim_1: 'gold' } | ref(:auth_hash_openid_connect) | :unsupported_scope | false
      { claim_1: 'gold' } | nil                 | ref(:auth_hash_openid_connect) | :admin_mode        | true
      nil                 | { claim_1: 'gold' } | ref(:auth_hash_openid_connect) | :admin_mode        | true
      {}                  | {}                  | ref(:auth_hash_openid_connect) | :admin_mode        | false
      {}                  | {}                  | ref(:auth_hash_openid_connect) | 'admin_mode'       | false
      {}                  | {}                  | ref(:auth_hash_openid_connect) | nil                | false
      {}                  | {}                  | ref(:auth_hash_other_provider) | :admin_mode        | false
      nil                 | nil                 | ref(:auth_hash_openid_connect) | :admin_mode        | false
    end

    with_them do
      it { is_expected.to eq expected_result }
    end
  end

  describe '.conditions_fulfilled?' do
    subject { described_class.conditions_fulfilled?(oauth: auth_hash_openid_connect, scope: :admin_mode) }

    before do
      stub_omniauth_setting(enabled: true, providers: [ommiauth_provider_config])
    end

    # rubocop:disable Layout/LineLength -- Avoid formatting to ensure one-line table syntax
    where(:included_id_token_claims, :required_id_token_claims, :auth_hash_openid_connect_extra_raw_info, :expected_result) do
      nil                                                      | nil                                         | { claim_1: 'gold' }                         | false
      {}                                                       | {}                                          | { claim_1: 'gold' }                         | false
      nil                                                      | { claim_1: 'gold' }                         | { claim_1: 'gold' }                         | true
      nil                                                      | { claim_1: 'gold' }                         | { claim_1: 'gold', claim_3: 'other_value' } | true
      nil                                                      | { claim_1: 'gold', claim_3: 'other_value' } | { claim_1: 'gold' }                         | false
      nil                                                      | { claim_1: 'gold' }                         | { claim_1: 'silver' }                       | false
      nil                                                      | { claim_1: 'gold' }                         | { claim_1: ['gold'] }                       | false
      nil                                                      | { claim_1: ['gold'] }                       | { claim_1: ['gold'] }                       | true
      nil                                                      | { claim_1: ['gold'] }                       | { claim_1: 'gold' }                         | false
      nil                                                      | { claim_1: 'gold' }                         | {}                                          | false
      nil                                                      | { claim_1: 'gold' }                         | { claim_1: nil }                            | false
      nil                                                      | { claim_1: 'gold' }                         | { claim_3: 'other_value' }                  | false
      { claim_2: [1, 2, 3] }                                   | nil                                         | { claim_2: 1 }                              | true
      { claim_2: [1, 2, 3] }                                   | nil                                         | { claim_2: 2 }                              | true
      { claim_2: 'mfa' }                                       | nil                                         | { claim_2: 'mfa' }                          | true
      { claim_2: %w[mfa fpt] }                                 | nil                                         | { claim_2: 'fpt' }                          | true
      { claim_2: %w[mfa fpt] }                                 | nil                                         | { claim_2: 'other_amr' }                    | false
      { claim_2: %w[mfa fpt] }                                 | nil                                         | { claim_2: 'mfa', claim_3: 'other_value' }  | true
      { claim_2: %w[gold silver], claim_3: %w[bronze copper] } | nil                                         | { claim_2: 'silver' }                       | false
      { claim_2: %w[gold silver], claim_3: %w[bronze copper] } | nil                                         | { claim_2: 'silver', claim_3: 'copper' }    | true
      { claim_1: 'gold' }                                      | { claim_1: 'gold' }                         | { claim_1: 'gold' }                         | true
      { claim_1: ['gold'] }                                    | { claim_1: 'gold' }                         | { claim_1: 'gold' }                         | true
      { claim_1: %w[gold silver] }                             | { claim_1: 'gold' }                         | { claim_1: 'gold' }                         | true
      { claim_1: %w[gold silver] }                             | { claim_1: 'gold' }                         | { claim_1: 'silver' }                       | true
      { claim_2: %w[mfa fpt] }                                 | { claim_1: 'gold' }                         | { claim_1: 'gold', claim_2: 'mfa' }         | true
      { claim_2: %w[mfa fpt] }                                 | { claim_1: 'gold' }                         | { claim_1: 'silver', claim_2: 'mfa' }       | true
      { claim_2: %w[mfa fpt] }                                 | { claim_1: 'gold' }                         | { claim_1: 'gold', claim_2: 'other_amr' }   | true
      { claim_2: %w[mfa fpt] }                                 | { claim_1: 'gold' }                         | { claim_1: 'silver', claim_2: 'other_amr' } | false
    end
    # rubocop:enable Layout/LineLength

    with_them do
      it { is_expected.to eq expected_result }
    end
  end

  describe '.authenticated_for_admin_mode?' do
    let(:session) { { omniauth_step_up_auth: step_up_auth_session } }

    subject { described_class.authenticated_for_admin_mode?(session) }

    # rubocop:disable Layout/LineLength -- Avoid formatting to ensure one-line table syntax
    where(:step_up_auth_session, :expected_result) do
      lazy { { 'openid_connect' => { admin_mode: { state: :authenticated } } } }                                                              | true
      lazy { { 'openid_connect' => { admin_mode: { state: :authenticated } },  'openid_connect_2' => { admin_mode: { state: :rejected } } } } | true
      lazy { { 'openid_connect' => { admin_mode: { state: :rejected } },       'openid_connect_2' => { admin_mode: { state: :rejected } } } } | false
      lazy { { 'openid_connect' => { other_scope: { state: :authenticated } }, 'openid_connect_2' => { admin_mode: { state: :rejected } } } } | false

      nil                                                                                                                                     | false
      {}                                                                                                                                      | false
    end
    # rubocop:enable Layout/LineLength

    with_them do
      it { is_expected.to eq expected_result }
    end
  end
end
