# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JSONWebToken::Project::BaseJwt, feature_category: :shared do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project) }
  let_it_be(:rsa_key) { OpenSSL::PKey::RSA.generate(3072) }

  let(:namespace) { project.namespace }
  let(:key_file) { Tempfile.new }
  let(:token) { described_class.new(project: project, user: user, key_file: key_file.path) }

  before do
    File.write(key_file, rsa_key)
  end

  after do
    key_file.unlink
  end

  describe '#key_file' do
    before do
      token['key'] = 'value'
    end

    subject(:decoded_value) { JWT.decode(token.encoded, rsa_key, true, { algorithm: 'RS256' }) }

    it { expect { decoded_value }.not_to raise_error }
    it { expect(decoded_value.first).to include('key' => 'value') }
  end

  describe '#payload', :aggregate_failures do
    let(:now) { Time.zone.now.to_i }
    let(:uuid) { SecureRandom.uuid }

    subject(:payload) { token.payload }

    before do
      allow(SecureRandom).to receive(:uuid).and_return(uuid)
    end

    it 'has registered claims', :freeze_time do
      expect(payload[:jti]).to eq(uuid)
      expect(payload[:iat]).to eq(now)
      expect(payload[:nbf]).to eq(now - described_class::DEFAULT_NOT_BEFORE_TIME)
      expect(payload[:exp]).to eq(now + described_class::DEFAULT_EXPIRE_TIME)
    end

    it 'has custom claims' do
      expect(payload[:namespace_id]).to eq(namespace.id.to_s)
      expect(payload[:namespace_path]).to eq(namespace.full_path)
      expect(payload[:project_id]).to eq(project.id.to_s)
      expect(payload[:project_path]).to eq(project.full_path)
      expect(payload[:user_id]).to eq(user.id.to_s)
      expect(payload[:user_login]).to eq(user.username)
      expect(payload[:user_email]).to eq(user.email)
      expect(payload[:user_access_level]).to be_nil
    end

    context 'with a developer role' do
      before_all do
        project.add_developer(user)
      end

      it 'has correct access level' do
        expect(payload[:user_access_level]).to eq('developer')
      end
    end
  end
end
