# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Security::SecretDetection::OauthApplication, feature_category: :secret_detection do
  describe '.with_token_digests' do
    let!(:app1) { create(:oauth_application, secret: 'hashed_token_1') }
    let!(:app2) { create(:oauth_application, secret: 'hashed_token_2') }
    let!(:app3) { create(:oauth_application, secret: 'different_token') }

    context 'when hashed_tokens is provided' do
      it 'returns applications with matching secret digests' do
        hashed_tokens = %w[hashed_token_1 hashed_token_2]

        result = described_class.with_token_digests(hashed_tokens)

        expect(result).to contain_exactly(app1, app2)
      end

      it 'returns empty relation when no matches found' do
        hashed_tokens = ['non_existent_token']

        result = described_class.with_token_digests(hashed_tokens)

        expect(result).to be_empty
      end

      it 'handles single token in array' do
        hashed_tokens = ['hashed_token_1']

        result = described_class.with_token_digests(hashed_tokens)

        expect(result).to contain_exactly(app1)
      end
    end

    context 'when hashed_tokens is blank' do
      it 'returns none scope for nil' do
        result = described_class.with_token_digests(nil)

        expect(result).to eq(described_class.none)
      end

      it 'returns none scope for empty array' do
        result = described_class.with_token_digests([])

        expect(result).to eq(described_class.none)
      end

      it 'returns none scope for empty string' do
        result = described_class.with_token_digests('')

        expect(result).to eq(described_class.none)
      end
    end
  end

  describe '.encode' do
    let(:raw_token) { 'my_secret_token_123' }

    it 'encodes raw token using Pbkdf2Sha512 transformer' do
      expect(::Gitlab::DoorkeeperSecretStoring::Token::Pbkdf2Sha512)
        .to receive(:transform_secret)
        .with(raw_token)
        .and_return('encoded_token_hash')

      result = described_class.encode(raw_token)

      expect(result).to eq('encoded_token_hash')
    end

    it 'handles empty token' do
      expect(::Gitlab::DoorkeeperSecretStoring::Token::Pbkdf2Sha512)
        .to receive(:transform_secret)
        .with('')
        .and_return('encoded_empty_hash')

      result = described_class.encode('')

      expect(result).to eq('encoded_empty_hash')
    end

    it 'handles nil token' do
      expect(::Gitlab::DoorkeeperSecretStoring::Token::Pbkdf2Sha512)
        .to receive(:transform_secret)
        .with(nil)
        .and_return('encoded_nil_hash')

      result = described_class.encode(nil)

      expect(result).to eq('encoded_nil_hash')
    end
  end

  describe 'inheritance' do
    it 'inherits from Doorkeeper::Application' do
      expect(described_class.superclass).to eq(::Doorkeeper::Application)
    end
  end
end
