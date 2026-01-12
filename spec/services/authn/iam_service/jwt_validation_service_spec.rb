# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Authn::IamService::JwtValidationService, feature_category: :system_access do
  include_context 'with IAM authentication setup'

  let_it_be(:user) { create(:user) }
  let(:service) { described_class.new(token: token_string) }

  subject(:result) { service.execute }

  shared_examples 'returns error' do |reason:, message:|
    it 'returns error with correct reason and message' do
      expect(result).to be_error
      expect(result.reason).to eq(reason)

      if message.is_a?(String)
        expect(result.message).to eq(message)
      else
        expect(result.message).to match(message)
      end
    end
  end

  shared_examples 'token validation error' do |message:|
    include_examples 'returns error', reason: :invalid_token, message: message

    it 'logs the failure' do
      expect(Gitlab::AuthLogger).to receive(:warn).with(
        message: 'IAM JWT validation failed',
        error_message: message.is_a?(String) ? message : anything
      )

      result
    end
  end

  describe '#execute' do
    context 'when IAM is disabled' do
      let(:token_string) { create_iam_jwt(user: user, issuer: iam_issuer, private_key: private_key, kid: kid) }

      before do
        stub_iam_service_config(enabled: false, url: iam_service_url)
      end

      include_examples 'returns error', reason: :disabled, message: 'IAM JWT authentication is disabled'
    end

    context 'when IAM is enabled' do
      context 'with valid token' do
        let(:token_string) do
          create_iam_jwt(user: user, scopes: 'api read_repository', issuer: iam_issuer,
            private_key: private_key, kid: kid)
        end

        it 'returns success with payload and scopes' do
          expect(result).to be_success
          expect(result.payload[:payload]['sub']).to eq("user:#{user.id}")
          expect(result.payload[:scopes]).to contain_exactly('api', 'read_repository')
        end
      end

      context 'with expired token' do
        let(:token_string) do
          create_iam_jwt(user: user, expires_at: 1.hour.ago, issuer: iam_issuer,
            private_key: private_key, kid: kid)
        end

        include_examples 'token validation error', message: 'Token has expired'
      end

      context 'with invalid issuer' do
        let(:token_string) do
          create_iam_jwt(user: user, issuer: 'https://evil.com', private_key: private_key, kid: kid)
        end

        include_examples 'token validation error', message: 'Invalid token issuer'
      end

      context 'with invalid audience' do
        let(:token_string) do
          create_iam_jwt(user: user, issuer: iam_issuer, private_key: private_key, kid: kid, aud: 'wrong')
        end

        include_examples 'token validation error', message: 'Invalid token audience'
      end

      context 'with invalid signature' do
        let(:wrong_key) { OpenSSL::PKey::RSA.new(2048) }
        let(:token_string) do
          create_iam_jwt(user: user, issuer: iam_issuer, private_key: wrong_key, kid: kid)
        end

        include_examples 'token validation error', message: /Signature verification failed/

        it 'retries with refreshed keys' do
          expect_next_instance_of(Authn::IamService::JwksClient) do |client|
            expect(client).to receive(:refresh_keys).once.and_call_original
          end

          result
        end
      end

      context 'with malformed token' do
        let(:token_string) { 'not-a-valid-jwt' }

        include_examples 'token validation error', message: /Invalid token format/
      end

      context 'with missing required claim' do
        let(:token_string) do
          create_iam_jwt(user: user, issuer: iam_issuer, private_key: private_key, kid: kid,
            exclude_claims: ['jti'])
        end

        include_examples 'token validation error', message: /Invalid token format/
      end

      context 'when JWKS fetch fails' do
        let(:token_string) do
          create_iam_jwt(user: user, issuer: iam_issuer, private_key: private_key, kid: kid)
        end

        before do
          stub_jwks_endpoint_connection_error(url: iam_service_url, error: Errno::ECONNREFUSED)
        end

        include_examples 'returns error', reason: :service_unavailable, message: /Cannot connect to IAM service/

        it 'does not log the failure' do
          expect(Gitlab::AuthLogger).not_to receive(:warn)
          result
        end
      end
    end
  end
end
