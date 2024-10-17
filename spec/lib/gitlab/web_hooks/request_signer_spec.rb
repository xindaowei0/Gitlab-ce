# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::WebHooks::RequestSigner, feature_category: :webhooks do
  let(:data) { 'sample request body' }
  let(:token) { 'secret_token' }
  let(:timestamp) { Time.now.to_i.to_s }

  subject(:request_signer) { described_class.new(data, token) }

  before do
    allow(Time).to receive(:now).and_return(Time.zone.at(timestamp.to_i))
  end

  describe '#initialize' do
    it 'sets the body, timestamp, and signing token' do
      expect(request_signer.send(:body)).to eq(data)
      expect(request_signer.send(:timestamp)).to eq(timestamp)
      expect(request_signer.send(:signing_token)).to eq(token)
    end
  end

  describe '#headers' do
    context 'when signing token is present' do
      it 'returns a hash with signature and timestamp headers' do
        headers = request_signer.headers

        expect(headers).to include(Gitlab::WebHooks::GITLAB_SIGNATURE)
        expect(headers).to include(Gitlab::WebHooks::GITLAB_SIGNATURE_TIMESTAMP)
        expect(headers[Gitlab::WebHooks::GITLAB_SIGNATURE_TIMESTAMP]).to eq(timestamp)
      end

      it 'generates a valid HMAC signature' do
        headers = request_signer.headers
        signature = headers[Gitlab::WebHooks::GITLAB_SIGNATURE]

        expected_key = "#{token}:#{timestamp}:#{data}"
        expected_signature = OpenSSL::HMAC.hexdigest("SHA256", expected_key, data)

        expect(signature).to eq(expected_signature)
      end
    end

    context 'when signing token is blank' do
      let(:token) { '' }

      it 'raises an ArgumentError' do
        expect { request_signer.headers }.to raise_error(ArgumentError, 'signing_token is blank')
      end
    end
  end
end
