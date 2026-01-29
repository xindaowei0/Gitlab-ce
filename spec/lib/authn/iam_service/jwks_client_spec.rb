# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Authn::IamService::JwksClient, :use_clean_rails_redis_caching, feature_category: :system_access do
  subject(:client) { described_class.new }

  let(:service_url) { 'https://iam.example.com' }
  let(:private_key) { OpenSSL::PKey::RSA.new(2048) }
  let(:kid) { 'test-key-id' }
  let(:jwk) { JWT::JWK.new(private_key, { use: 'sig', kid: kid }) }
  let(:jwks_response) { { 'keys' => [jwk.export] } }
  let(:success_response) do
    instance_double(HTTParty::Response, success?: true, parsed_response: jwks_response,
      headers: { "Cache-Control" => "public, max-age=3600, must-revalidate" })
  end

  before do
    allow(Gitlab.config.authn.iam_service).to receive_messages(
      enabled: true,
      url: service_url,
      audience: 'gitlab-rails'
    )
    allow(Gitlab::HTTP).to receive(:get).and_return(success_response)
  end

  describe '#fetch_key_by_kid' do
    context 'when key is found in cache' do
      before do
        client.fetch_key_by_kid(kid)
      end

      it 'returns the key without refreshing' do
        key = client.fetch_key_by_kid(kid)
        expect(key).to be_a(OpenSSL::PKey::RSA)

        expect(Gitlab::HTTP).to have_received(:get).with("#{service_url}/.well-known/jwks.json", timeout: 2).once
      end
    end

    context 'when key is not found but found after refresh' do
      let(:new_key) { OpenSSL::PKey::RSA.new(2048) }
      let(:new_kid) { 'new-key-id' }
      let(:new_jwk) { JWT::JWK.new(new_key, { use: 'sig', kid: new_kid }) }
      let(:new_jwks_response) { { 'keys' => [new_jwk.export] } }
      let(:new_success_response) do
        instance_double(HTTParty::Response, success?: true, parsed_response: new_jwks_response,
          headers: { "Cache-Control" => "max-age=3600" })
      end

      it 'refreshes JWKS and returns the new key' do
        # Populate cache with old keys
        client.fetch_key_by_kid(kid)
        expect(Gitlab::HTTP).to have_received(:get).once

        # Try to fetch new key - should trigger refresh
        allow(Gitlab::HTTP).to receive(:get).and_return(new_success_response)
        key = client.fetch_key_by_kid(new_kid)

        expect(key).to be_a(OpenSSL::PKey::RSA)
        # Once for initial, once for refresh
        expect(Gitlab::HTTP).to have_received(:get).twice
      end
    end

    context 'when key is not found even after refresh' do
      it 'raises KeyNotFoundError' do
        expect do
          client.fetch_key_by_kid('non-existent-kid')
        end.to raise_error(described_class::KeyNotFoundError, /not found in JWKS/)
      end
    end

    context 'when HTTP request fails' do
      before do
        allow(Gitlab::HTTP).to receive(:get).and_return(instance_double(HTTParty::Response, success?: false, code: 500))
      end

      it 'raises JwksFetchFailedError' do
        expect do
          client.fetch_key_by_kid(kid)
        end.to raise_error(described_class::JwksFetchFailedError, /Failed to fetch JWKS/)
      end
    end

    context 'when connection fails' do
      before do
        allow(Gitlab::HTTP).to receive(:get).and_raise(Errno::ECONNREFUSED)
      end

      it 'tracks and raises error' do
        expect(Gitlab::ErrorTracking).to receive(:track_exception).with(instance_of(Errno::ECONNREFUSED))

        expect do
          client.fetch_key_by_kid(kid)
        end.to raise_error(described_class::JwksFetchFailedError, /Cannot connect/)
      end
    end

    context 'when service URL not configured' do
      before do
        allow(Gitlab.config.authn.iam_service).to receive(:url).and_return(nil)
      end

      it 'raises ConfigurationError' do
        expect do
          client.fetch_key_by_kid(kid)
        end.to raise_error(described_class::ConfigurationError, /not configured/)
      end
    end

    context 'when JWKS format is invalid' do
      before do
        allow(Gitlab::HTTP).to receive(:get).and_return(
          instance_double(HTTParty::Response, success?: true, parsed_response: 'invalid',
            headers: { "Cache-Control" => "max-age=3600" })
        )
      end

      it 'raises JwksFetchFailedError' do
        expect do
          client.fetch_key_by_kid(kid)
        end.to raise_error(described_class::JwksFetchFailedError, /malformed key data/)
      end
    end

    context 'when refresh fails but stale cache exists' do
      it 'uses stale cache with short TTL' do
        # Populate cache
        client.fetch_key_by_kid(kid)
        expect(Gitlab::HTTP).to have_received(:get).once

        # Simulate key rotation - new kid not in cache, but refresh fails
        allow(Gitlab::HTTP).to receive(:get).and_raise(Errno::ECONNREFUSED)

        expect(Gitlab::AuthLogger).to receive(:warn).with(
          hash_including(message: 'JWKS refresh failed, using stale cache')
        )

        # Should still raise because kid not in stale cache either
        expect do
          client.fetch_key_by_kid('new-kid-not-in-cache')
        end.to raise_error(described_class::KeyNotFoundError)
      end
    end

    context 'with cache-control header' do
      it 'extracts TTL from capitalized Cache-Control header with directives', :clean_gitlab_redis_cache do
        response = instance_double(HTTParty::Response,
          success?: true,
          parsed_response: jwks_response,
          headers: { 'Cache-Control' => 'public, max-age=7200' })

        allow(Gitlab::HTTP).to receive(:get).and_return(response)
        allow(Rails.cache).to receive(:write).and_call_original

        client.fetch_key_by_kid(kid)

        expect(Rails.cache).to have_received(:write).with(
          "iam:jwks:#{service_url}",
          instance_of(JWT::JWK::Set),
          expires_in: 7200.seconds
        )
      end

      it 'extracts TTL from lowercase cache-control header', :clean_gitlab_redis_cache do
        response = instance_double(HTTParty::Response,
          success?: true,
          parsed_response: jwks_response,
          headers: { 'cache-control' => 'max-age=3600' })

        allow(Gitlab::HTTP).to receive(:get).and_return(response)
        allow(Rails.cache).to receive(:write).and_call_original

        client.fetch_key_by_kid(kid)

        expect(Rails.cache).to have_received(:write).with(
          "iam:jwks:#{service_url}",
          instance_of(JWT::JWK::Set),
          expires_in: 3600.seconds
        )
      end

      it 'uses default TTL when no cache-control header', :clean_gitlab_redis_cache do
        response = instance_double(HTTParty::Response,
          success?: true,
          parsed_response: jwks_response,
          headers: {})

        allow(Gitlab::HTTP).to receive(:get).and_return(response)
        allow(Rails.cache).to receive(:write).and_call_original

        client.fetch_key_by_kid(kid)

        expect(Rails.cache).to have_received(:write).with(
          "iam:jwks:#{service_url}",
          instance_of(JWT::JWK::Set),
          expires_in: described_class::DEFAULT_CACHE_TTL
        )
      end

      it 'uses default TTL when cache-control has no max-age directive', :clean_gitlab_redis_cache do
        response = instance_double(HTTParty::Response,
          success?: true,
          parsed_response: jwks_response,
          headers: { 'cache-control' => 'no-cache, no-store' })

        allow(Gitlab::HTTP).to receive(:get).and_return(response)
        allow(Rails.cache).to receive(:write).and_call_original

        client.fetch_key_by_kid(kid)

        expect(Rails.cache).to have_received(:write).with(
          "iam:jwks:#{service_url}",
          instance_of(JWT::JWK::Set),
          expires_in: described_class::DEFAULT_CACHE_TTL
        )
      end
    end
  end
end
