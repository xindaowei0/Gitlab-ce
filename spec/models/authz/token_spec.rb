# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Authz::Token, feature_category: :permissions do
  subject(:token) { described_class.new(jwt, key.public_key) }

  let_it_be(:user) { create(:user) }
  let_it_be(:key) { OpenSSL::PKey::RSA.generate(3072) }
  let_it_be(:kid) { key.public_key.to_jwk[:kid] }

  let(:jwt) { ::JSONWebToken::RSAToken.encode(body, key, kid) }
  let(:body) { {} }

  describe '#subject' do
    let(:expected_error) { ::Gitlab::Graphql::Errors::ArgumentError }

    context 'when the `sub` claim is not present' do
      it { expect { token.subject }.to raise_error(expected_error) }
    end

    context 'when the `sub` claim is not a Global ID' do
      let(:body) { { sub: 1 } }

      it { expect { token.subject }.to raise_error(expected_error) }
    end

    context 'when the `sub` claim is the wrong type' do
      let(:body) { { sub: user.to_global_id.to_s } }

      it { expect { token.subject(expected_type: ::Ci::Build) }.to raise_error(expected_error) }
    end

    context 'when the `sub` claim is provided' do
      let(:body) { { sub: user.to_global_id.to_s } }

      it { expect(token.subject).to eq(user) }

      context 'when the expected type matches' do
        it { expect(token.subject(expected_type: ::User)).to eq(user) }
      end
    end
  end

  describe '#allowed?' do
    let(:project) { build_stubbed(:project) }

    it { is_expected.not_to be_allowed(:read_project, project) }

    context 'when a scope claim does not contain the target permission' do
      let(:body) { { scope: { read_code: [project.to_global_id.to_s] } } }

      it { is_expected.not_to be_allowed(:read_project, project) }
    end

    context 'when the scope claim contains the target permission for a different resource' do
      let(:other_project) { build_stubbed(:project) }
      let(:body) { { scope: { read_project: [other_project.to_global_id.to_s] } } }

      it { is_expected.not_to be_allowed(:read_project, project) }
    end

    context 'when the scope claim contains the target permission for the target resource' do
      let(:body) { { scope: { read_project: [project.to_global_id.to_s] } } }

      it { is_expected.to be_allowed(:read_project, project) }
    end

    context 'when the resource is nil' do
      it { is_expected.not_to be_allowed(:read_project, nil) }
    end
  end

  describe '#store_in', :request_store do
    subject(:execute) { token.store_in(storage, user) }

    let(:storage) { Gitlab::SafeRequestStore }

    it { expect { execute }.to change { storage["authz:users:#{user.id}:token"] }.from(nil).to(token) }
  end

  describe '.provided?', :request_store do
    subject { described_class.provided?(user) }

    it { is_expected.to be(false) }

    context 'when the token is provided' do
      before do
        token.store_in(Gitlab::SafeRequestStore, user)
      end

      it { is_expected.to be(true) }

      context 'when `jwt_ci_job_token` is disabled' do
        before do
          stub_feature_flags(jwt_ci_job_token: false)
        end

        it { is_expected.to be(false) }
      end
    end
  end

  describe '.allowed?', :request_store do
    let(:permission) { :read_foo }
    let(:project) { build_stubbed(:project) }
    let(:body) do
      {
        sub: user.to_global_id.to_s,
        scope: { permission => [project.to_global_id.to_s] }
      }
    end

    subject { described_class.allowed?(user, permission, project) }

    it { is_expected.to be_nil }

    context 'when the token is provided' do
      before do
        token.store_in(Gitlab::SafeRequestStore, user)
      end

      it { is_expected.to be(true) }

      context 'when `jwt_ci_job_token` is disabled' do
        before do
          stub_feature_flags(jwt_ci_job_token: false)
        end

        it { is_expected.to be(false) }
      end
    end
  end

  describe '.from', :request_store do
    subject(:fetch) { described_class.from(storage, user) }

    let(:storage) { Gitlab::SafeRequestStore }

    it { is_expected.to be_nil }

    context 'when a token is stored for a user' do
      before do
        token.store_in(storage, user)
      end

      it { is_expected.to eq(token) }

      context 'when looking up the token for another user' do
        let(:other_user) { build_stubbed(:user) }

        it { expect(described_class.from(storage, other_user)).to be_nil }
      end
    end
  end

  describe '.cache_key_for' do
    it { expect(described_class.cache_key_for(user)).to eq("authz:users:#{user.id}:token") }
    it { expect(described_class.cache_key_for(nil)).to be_nil }
  end

  describe '.jwt' do
    context 'with valid parameters' do
      subject(:jwt) do
        described_class.jwt(subject: user, key: key, permissions: {
          read_project: [project]
        })
      end

      let_it_be(:user) { create(:user) }
      let_it_be(:project) { create(:project) }
      let_it_be(:key) { OpenSSL::PKey::RSA.generate(3072) }

      it 'generates a signed JWT' do
        expect(jwt).to be_present

        header, encoded_body, signature = jwt.split('.', 3)
        body = Gitlab::Json.parse(Base64.decode64(encoded_body))

        expect(header).to be_present
        expect(body).to be_present
        expect(body["iss"]).to be_present
        expect(body["aud"]).to be_present
        expect(body["sub"]).to eq(user.to_global_id.to_s)
        expect(body["scope"]).to eq({ "read_project" => [project.to_global_id.to_s] })
        expect(signature).to be_present
      end
    end
  end
end
