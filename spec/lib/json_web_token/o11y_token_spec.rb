# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JSONWebToken::O11yToken, feature_category: :observability do
  let(:o11y_api_url) { 'http://localhost:8080/api/v1' }
  let(:email) { 'test@example.com' }
  let(:password) { 'password123' }
  let(:success_response) do
    {
      'userId' => '123',
      'accessJwt' => 'access_token',
      'refreshJwt' => 'refresh_token'
    }
  end

  before do
    stub_env('O11Y_API_URL', o11y_api_url)
    stub_env('O11Y_EMAIL', email)
    stub_env('O11Y_PASSWORD', password)
  end

  describe '.generate_tokens' do
    context 'when the request is successful' do
      before do
        stub_request(:post, "#{o11y_api_url}/login")
          .with(
            body: { email: email, password: password }.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
          .to_return(
            status: 200,
            body: success_response.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns tokens and user ID' do
        result = described_class.generate_tokens

        expect(result).to eq(
          userId: '123',
          accessJwt: 'access_token',
          refreshJwt: 'refresh_token'
        )
      end
    end

    context 'when the request fails with an error' do
      before do
        stub_request(:post, "#{o11y_api_url}/login")
          .to_raise(SocketError.new('Failed to open TCP connection'))
      end

      it 'returns an empty hash' do
        expect(Gitlab::ErrorTracking).to receive(:log_exception)
        expect(described_class.generate_tokens).to eq({})
      end
    end

    context 'when the response is not successful' do
      before do
        stub_request(:post, "#{o11y_api_url}/login")
          .to_return(status: 401, body: { error: 'Unauthorized' }.to_json)
      end

      it 'returns an empty hash' do
        expect(described_class.generate_tokens).to eq({})
      end
    end

    context 'when environment variables are not set' do
      before do
        stub_env('O11Y_API_URL', nil)
        stub_env('O11Y_EMAIL', nil)
        stub_env('O11Y_PASSWORD', nil)
      end

      it 'raises an error when credentials are missing' do
        expect { described_class.generate_tokens }.to raise_error(RuntimeError, 'O11Y_EMAIL is not set')
      end

      context 'in development environment' do
        before do
          allow(Rails.env).to receive(:development?).and_return(true)
        end

        it 'uses default API URL but still requires credentials' do
          expect { described_class.generate_tokens }.to raise_error(RuntimeError, 'O11Y_EMAIL is not set')
        end
      end
    end
  end
end
