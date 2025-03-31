# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Security::SecretDetection::TokenLookupService, feature_category: :secret_detection do
  let(:service) { described_class.new }
  let(:token_value) { 'glpat-vzDNJu3Lvh4YCCekKsnx' }
  let(:token_value_2) { 'gldt-zzSXZdcscf49V2s_81e_' }
  let(:token_digest) { Gitlab::CryptoHelper.sha256(token_value) }
  let(:token_digest_2) { Gitlab::CryptoHelper.sha256(token_value_2) }

  describe '#find' do
    context 'with personal access token' do
      let(:user) { create(:user) }
      let(:personal_access_token) { create(:personal_access_token, user: user) }

      before do
        # Directly update the token digest in the database
        personal_access_token.update_column(:token_digest, token_digest)
      end

      it 'finds the token by its value and type' do
        result = service.find(token_value, 'gitlab_personal_access_token')

        expect(result).to eq(personal_access_token)
      end
    end

    context 'with deploy token' do
      let(:project) { create(:project) }
      let(:deploy_token) { create(:deploy_token, projects: [project]) }

      before do
        # Directly update the token digest in the database
        deploy_token.update_column(:token_digest, token_digest_2)
      end

      it 'finds the token by its value and type' do
        result = service.find(token_value_2, 'gitlab_deploy_token')

        expect(result).to eq(deploy_token)
      end
    end

    context 'with unknown token type' do
      it 'returns nil' do
        result = service.find(token_value, 'unknown_token_type')

        expect(result).to be_nil
      end
    end

    context 'when token not found in database' do
      it 'returns nil' do
        # No token with this digest exists in the database
        result = service.find('glpat-doesnotexistCCekKsnx', 'gitlab_personal_access_token')

        expect(result).to be_nil
      end
    end
  end
end
