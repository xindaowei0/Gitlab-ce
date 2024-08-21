# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Auth::DpopAuthenticationService, feature_category: :system_access do
  # Create the feed_token and static_object_token for the user
  let_it_be(:user, freeze: true) { create(:user).tap(&:feed_token).tap(&:static_object_token) }
  let(:keys) { user.keys.signing }
  let_it_be(:personal_access_token, freeze: true) { create(:personal_access_token, user: user) }

  let(:ssh_public_key) do
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC1ZgRbeixURy9/HxU5r5O3Xobnw1bmQx3dyFMkRLMFCy" \
      "8aVkBvMw6CAc+81miOv+Sg/CZA2DKBAiEz0YwgPlD32o0q/OR5JdFAMH7e5IObm/4wr8dqm4JDE6eZ6f" \
      "eO+0tFwlrPnV8oiymw4SXeJLJf0n9f7HhH7xJJdWOOQZ2Ku/KMuNdf0aWYhbywUFWN4k5JtwCdEBxZYM" \
      "NqRYv28i76j3rTm7hBMyor7B2+3lPfeUQpTJkW1UBwUDAYeKZAl6HgZPE9DmcaDSRVViLErp00/iaQSs" \
      "MxlDSvhaOWARxFgFVNX7iV6S2MNaxah2CrPOyhBA2f2QSdQIQRB/NYjZivROMKaHmaflSB7VVUWyKWPR" \
      "QfSHbCgbnLpjYyoG7W+mRZ47i9+DeQLsBcIXjTJF/XfcV0iotFxPXiQk5h42+Oi+4YdGWerNl3JY15Dj" \
      "6QG1Q5UD8J026H4/P/2mPytFTb3iA9jmWEveF6nMC9RVNmqEep51/ZsL1zfenX3vr9Nl0= example@gitlab.com"
  end

  let(:private_key) do
    "-----BEGIN RSA PRIVATE KEY-----" \
      "\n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" \
      "\n-----END RSA PRIVATE KEY-----"
  end

  let(:pkey) { OpenSSL::PKey::RSA.new(private_key) }
  let(:fingerprint) { create_fingerprint(keys.find_by(key: ssh_public_key).key) }
  let(:public_key) do
    {
      kty: "RSA",
      n: Base64.urlsafe_encode64(pkey.n.to_s(2), padding: false),
      e: Base64.urlsafe_encode64(pkey.e.to_s(2), padding: false)
    }
  end

  let(:dpop_token) do
    create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
      ath: generate_ath(personal_access_token))
  end

  before do
    user.keys.create!(
      title: "Sample key #{user.id}",
      key: ssh_public_key
    )

    user.user_preference.update!(dpop_enabled: true)
  end

  def generate_ath(pat)
    Base64.urlsafe_encode64(Digest::SHA256.digest(pat.token), padding: false)
  end

  def create_dpop_proof(alg, typ, kid, public_key, private_key, htu: '', htm: '', ath: nil, iat: Time.now.to_i, exp: Time.now.to_i + (4 * 3600)) # rubocop:disable Metrics/ParameterLists -- all params needed for edge cases
    headers = create_headers(alg, typ, public_key, kid)

    jti = SecureRandom.uuid

    payload = create_payload(
      htu: htu, htm: htm, ath: ath, iat: iat, jti: jti, exp: exp)

    JWT.encode(payload, private_key, alg, headers)
  end

  def create_headers(alg, typ, public_key, kid)
    if kid == ""
      {
        alg: alg,
        typ: typ,
        jwk: public_key
      }
    else
      {
        alg: alg,
        typ: typ,
        jwk: public_key,
        kid: kid
      }
    end
  end

  def create_payload(htu:, htm:, ath: nil, iat: Time.now.to_i, jti: SecureRandom.uuid, exp: Time.now.to_i + (4 * 3600))
    if exp == ""
      {
        htu: htu,
        htm: htm,
        ath: ath,
        iat: iat,
        jti: jti
      }
    else
      {
        htu: htu,
        htm: htm,
        ath: ath,
        iat: iat,
        jti: jti,
        exp: exp
      }
    end
  end

  def create_fingerprint(key)
    Gitlab::SSHPublicKey.new(key).fingerprint_sha256
  end

  describe '#dpop_enabled?' do
    it 'returns false' do
      user.user_preference.update!(dpop_enabled: false)

      service = described_class.new(user, nil, nil)
      expect(service.send(:dpop_enabled?)).to be_falsey
    end
  end

  describe '#find_key_from_dpop_proof?' do
    it 'raises no error' do
      user.user_preference.update!(dpop_enabled: false)

      service = described_class.new(user, dpop_token, personal_access_token.token)
      expect(service.send(:find_key_from_dpop_proof)).to eq(ssh_public_key)
    end
  end

  describe '#get_header_from_token' do
    it 'raises error for malformed JWT token' do
      service = described_class.new(user, "malformed_token", personal_access_token.token)
      expect do
        service.send(:get_header_from_token)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Malformed JWT, unable to decode. Not enough or too many segments")
    end
  end

  describe '#validate_header!' do
    it 'raises error when no kid in JWK' do
      service = described_class.new(user, dpop_token, personal_access_token.token)

      expect do
        service.send(:validate_header!, { "kid" => nil, "alg" => 'RS512' })
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: No kid in JWT, unable to fetch key")
    end

    # Remove this after support for ED25519 is added
    it 'raises error when no kid in JWK' do
      service = described_class.new(user, dpop_token, personal_access_token.token)

      expect do
        service.send(:validate_header!, { "kid" => '123', "alg" => 'ED25519' })
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Currently only RSA keys are supported")
    end
  end

  describe 'validate_key_algo!' do
    it 'raises error for unsupported algorithm' do
      service = described_class.new(user, dpop_token, personal_access_token.token)

      expect do
        service.send(:validate_key_algo!, "ssh-ed25519 publickey")
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Currently only RSA keys are supported")
    end
  end

  describe 'validate_dpop_proof!' do
    it 'raises error for None algorithm' do
      service = described_class.new(user, dpop_token, personal_access_token.token)
      allow(service).to receive(:get_dpop_algorithm).and_return(nil)
      expect do
        service.send(:validate_dpop_proof!, "ssh-rsa publickey")
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: None algorithm is not supported")
    end
  end

  describe '#public_key' do
    it 'raises error for invalid public key' do
      service = described_class.new(user, nil, nil)

      expect do
        service.send(:public_key, "ssh-rsa publickey")
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to parse public key. bad data format")
    end
  end

  describe '#decode_token' do
    it 'raises error for invalid dpop token' do
      service = described_class.new(user, 'malformed_token', personal_access_token.token)

      parsed_public_key = service.send(:public_key, ssh_public_key)

      expect do
        service.send(:decode_token, parsed_public_key, 'RS512')
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to decode JWT. Not enough or too many segments")
    end
  end

  describe '#get_dpop_algorithm' do
    it 'returns parsed algorithm' do
      service = described_class.new(user, nil, nil)

      expect(service.send(:get_dpop_algorithm, "ssh-rsa publickey")).to eq("RS512")
    end
  end

  describe '#validate_decoded_token!' do
    it 'returns nil for no token' do
      service = described_class.new(user, nil, nil)

      expect do
        service.send(:validate_decoded_token!, nil)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Unable to decode JWT")
    end
  end

  describe '#validate_ath!' do
    it 'returns when ath matches access token' do
      service = described_class.new(user, nil, personal_access_token.token)

      expect(service.send(:validate_ath!,
        [{ 'ath' => Base64.urlsafe_encode64(Digest::SHA256.digest(personal_access_token.token),
          padding: false) }])).to be_nil
    end
  end

  describe '#validate_key_type!' do
    it 'raises error for missing JWK' do
      service = described_class.new(user, nil, nil)

      expect do
        service.send(:validate_key_type!, nil, [nil, {}])
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Failed to parse JWK")
    end
  end

  describe '#validate_dpop_header_count' do
    it 'raises error for empty dpop header' do
      service = described_class.new(user, nil, nil)

      expect do
        service.send(:validate_dpop_header_count)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: No DPoP header in request")
    end
  end

  describe '#execute' do
    context 'when dpop is disabled' do
      it 'returns nil' do
        user.user_preference.update!(dpop_enabled: false)

        service = described_class.new(user, dpop_token, personal_access_token.token)
        allow(service).to receive(:dpop_enabled?).and_return(false)
        expect(service.execute).to be_nil
      end
    end

    context 'when there is no pat' do
      it 'returns nil' do
        service = described_class.new(user, dpop_token, nil)
        expect(service.execute).to be_nil
      end
    end

    context 'when there is no dpop token' do
      it 'returns nil' do
        service = described_class.new(user, nil, personal_access_token.token)
        expect do
          service.execute
        end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: No DPoP header in request")
      end
    end

    context 'with invalid dpop header' do
      it 'raises error for more than 1 dpop header' do
        expect do
          described_class.new(user, "#{dpop_token},#{dpop_token}",
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: Only 1 DPoP header is allowed in request")
      end

      it 'raises error for empty dpop header' do
        expect do
          described_class.new(user, nil,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: No DPoP header in request")
      end

      it 'raises error when no matching key found' do
        fingerprint = "SHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug"
        dpop_token = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
          ath: generate_ath(personal_access_token), exp: Time.now.to_i - (4 * 3600))

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: No matching key found")
      end

      it 'raises error for invalid typ' do
        dpop_token = create_dpop_proof("RS512", "dpop+jwt+invalid", fingerprint, public_key, pkey,
          ath: generate_ath(personal_access_token))

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Invalid typ value in JWT")
      end

      it 'raises error for invalid jwt' do
        expect do
          described_class.new(user, "malformed_token",
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError)
      end

      it 'raises error for invalid ath' do
        dpop_token = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
          ath: 'invalid_access_token_hash')

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: Incorrect access token hash in JWT")
      end

      it 'raises error for invalid jwk' do
        public_key = {
          kty: "RSA",
          n: "invalid",
          e: Base64.urlsafe_encode64(pkey.e.to_s(2), padding: false)
        }

        dpop_token = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
          ath: generate_ath(personal_access_token))

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Failed to parse JWK")
      end

      it 'raises error for expired token' do
        dpop_token = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
          ath: generate_ath(personal_access_token), exp: Time.now.to_i - (4 * 3600))

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Signature expired")
      end

      it 'raises error for missing claims' do
        dpop_token = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
          ath: generate_ath(personal_access_token), exp: "")

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Missing required claim exp")
      end

      it 'raises error for no kid' do
        fingerprint = ""

        dpop_token = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
          ath: generate_ath(personal_access_token), exp: Time.now.to_i - (4 * 3600))

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: No kid in JWT, unable to fetch key")
      end

      it 'raises error for malformed kid' do
        fingerprint = "SHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug:ABCD"

        dpop_token = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key, pkey,
          ath: generate_ath(personal_access_token), exp: Time.now.to_i - (4 * 3600))

        expect do
          described_class.new(user, dpop_token,
            personal_access_token.token).execute
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: Malformed fingerprint value in kid")
      end
    end
  end
end
