# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::DpopToken, feature_category: :system_access do
  include Auth::DpopTokenHelper

  let_it_be(:user, freeze: true) { create(:user) }
  let_it_be(:personal_access_token, freeze: true) { create(:personal_access_token, user: user) }

  # `ssh_public_key` and `ssh_private_key` are not real secrets. They are a key pair generated solely for this spec.
  # they can be generated using ssh-keygen
  let(:ssh_public_key) do
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC1ZgRbeixURy9/HxU5r5O3Xobnw1bmQx3dyFMkRLMFCy" \
      "8aVkBvMw6CAc+81miOv+Sg/CZA2DKBAiEz0YwgPlD32o0q/OR5JdFAMH7e5IObm/4wr8dqm4JDE6eZ6f" \
      "eO+0tFwlrPnV8oiymw4SXeJLJf0n9f7HhH7xJJdWOOQZ2Ku/KMuNdf0aWYhbywUFWN4k5JtwCdEBxZYM" \
      "NqRYv28i76j3rTm7hBMyor7B2+3lPfeUQpTJkW1UBwUDAYeKZAl6HgZPE9DmcaDSRVViLErp00/iaQSs" \
      "MxlDSvhaOWARxFgFVNX7iV6S2MNaxah2CrPOyhBA2f2QSdQIQRB/NYjZivROMKaHmaflSB7VVUWyKWPR" \
      "QfSHbCgbnLpjYyoG7W+mRZ47i9+DeQLsBcIXjTJF/XfcV0iotFxPXiQk5h42+Oi+4YdGWerNl3JY15Dj" \
      "6QG1Q5UD8J026H4/P/2mPytFTb3iA9jmWEveF6nMC9RVNmqEep51/ZsL1zfenX3vr9Nl0= example@gitlab.com"
  end

  let(:ssh_private_key) do
    "-----BEGIN RSA PRIVATE KEY-----" \
      "\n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" \
      "\n-----END RSA PRIVATE KEY-----"
  end

  let(:keys) { user.keys.signing }
  let(:openssl_private_key) { OpenSSL::PKey::RSA.new(ssh_private_key) }
  let(:fingerprint) { create_fingerprint(keys.find_by(key: ssh_public_key).key) }
  let(:public_key_in_jwk) do
    {
      kty: "RSA",
      n: Base64.urlsafe_encode64(openssl_private_key.n.to_s(2), padding: false),
      e: Base64.urlsafe_encode64(openssl_private_key.e.to_s(2), padding: false)
    }
  end

  let(:alg) { "RS512" }
  let(:typ) { "dpop+jwt" }
  let(:valid_dpop_proof) do
    create_dpop_proof(alg, typ, fingerprint, public_key_in_jwk, openssl_private_key,
      ath: generate_ath(personal_access_token))
  end

  before do
    user.keys.create!(
      title: "Sample key #{user.id}",
      key: ssh_public_key
    )

    user.user_preference.update!(dpop_enabled: true)
  end

  describe '.dpop_enabled_for_user?' do
    it 'returns true if DPoP is enabled for the user' do
      expect(described_class.dpop_enabled_for_user?(user)).to be true
    end

    it 'returns false if DPoP is not enabled for the user' do
      user.dpop_enabled = (false)
      expect(described_class.dpop_enabled_for_user?(user)).to be false
    end
  end

  describe '#initialize' do
    context 'when the token is valid' do
      it 'initializes with valid token' do
        expect { described_class.new(valid_dpop_proof) }.not_to raise_error
      end
    end

    context 'when the token is invalid' do
      let(:invalid_token) { "this_is_obviously_not_a_valid_jwt" }

      it 'raises DpopValidationError' do
        expect do
          described_class.new(invalid_token)
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: Malformed JWT, unable to decode. Not enough or too many segments")
      end
    end

    context 'when the token is nil' do
      it 'raises ArgumentError' do
        expect { described_class.new(nil) }.to raise_error(ArgumentError)
      end
    end
  end

  describe '#unsafe_check_well_formed_header!' do
    it 'does not raise an error for well-formed header' do
      dpop_token = described_class.new(valid_dpop_proof)
      expect { dpop_token.unsafe_check_well_formed_header! }.not_to raise_error
    end

    it 'raises DpopValidationError for invalid typ' do
      invalid_typ_dpop_proof = create_dpop_proof("RS512", "dpop+jwt+invalid", fingerprint, public_key_in_jwk,
        openssl_private_key, ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(invalid_typ_dpop_proof)

      expect do
        dpop_token.unsafe_check_well_formed_header!
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Invalid typ value in JWT")
    end

    it 'raises DpopValidationError when kid is missing' do
      fingerprint = ""
      missing_kid_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk,
        openssl_private_key, ath: generate_ath(personal_access_token))

      dpop_token = described_class.new(missing_kid_dpop_proof)
      expect do
        dpop_token.unsafe_check_well_formed_header!
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: No kid in JWT, unable to fetch key")
    end

    it 'raises DpopValidationError for unsupported algorithms' do
      dpop_proof = create_dpop_proof("RS256", "dpop+jwt", fingerprint, public_key_in_jwk, openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(dpop_proof)

      expect do
        dpop_token.unsafe_check_well_formed_header!
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Currently only RSA keys are supported")
    end
  end

  describe '#valid_for_user_and_pat!' do
    let(:dpop_token) { described_class.new(valid_dpop_proof) }
    let(:plaintext_pat) { personal_access_token.token }

    it 'does not raise an error for valid user and PAT' do
      expect { dpop_token.valid_for_user_and_pat!(user, plaintext_pat) }.not_to raise_error
    end
  end

  describe '#algorithm_from_users_public_key!' do
    let(:dpop_token) { described_class.new(valid_dpop_proof) }

    it 'returns the algorithm from the public key' do
      expect(dpop_token.send(:algorithm_from_users_public_key!, ssh_public_key)).to eq('ssh-rsa')
    end

    it 'raises an error if the key is empty' do
      expect do
        dpop_token.send(:algorithm_from_users_public_key!,
          '')
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to extract algorithm from the public key")
    end
  end

  describe '#valid_for_user!' do
    it 'validates the DPoP token for the user' do
      dpop_token = described_class.new(valid_dpop_proof)
      expect { dpop_token.send(:valid_for_user!, user) }.not_to raise_error
    end

    it 'raises an error for JWT with expired signature' do
      expired_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk, openssl_private_key,
        ath: generate_ath(personal_access_token), exp: Time.now.to_i - 300)
      dpop_token = described_class.new(expired_dpop_proof)

      expect do
        dpop_token.send(:valid_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to decode JWT. Signature has expired")
    end

    it 'raises an error for JWT with missing claim' do
      expired_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk, openssl_private_key,
        ath: generate_ath(personal_access_token), exp: "")
      dpop_token = described_class.new(expired_dpop_proof)

      expect do
        dpop_token.send(:valid_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to decode JWT. Missing required claim exp")
    end
  end

  describe '#signing_key_for_user!' do
    it 'returns key when matching key is found' do
      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk, openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(dpop_proof)

      expect(dpop_token.send(:signing_key_for_user!, user)).to eq(ssh_public_key)
    end

    it 'raises an error if no matching key is found' do
      # change the fingerprint value of the user's SSH key
      fingerprint = "SHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug"
      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk, openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(dpop_proof)

      expect do
        dpop_token.send(:signing_key_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: No matching key found")
    end

    it 'raises an error for unsupported algorithms' do
      dpop_token = described_class.new(valid_dpop_proof)

      allow(dpop_token).to receive(:algorithm_from_users_public_key!).and_return('not-ssh-rsa')
      expect do
        dpop_token.send(:signing_key_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Currently only RSA keys are supported")
    end
  end

  describe '#valid_access_token_hash_for!' do
    let(:dpop_token) { described_class.new(valid_dpop_proof) }

    it 'does not raise an error for a correct access token hash' do
      plaintext = personal_access_token.token

      expect { dpop_token.send(:valid_access_token_hash_for!, plaintext) }.not_to raise_error
    end

    it 'raises an error for an incorrect access token hash' do
      plaintext = "not-personal-access-token"

      expect do
        dpop_token.send(:valid_access_token_hash_for!,
          plaintext)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Incorrect access token hash in JWT")
    end
  end

  describe '#convert_public_key_to_openssh_key!' do
    let(:dpop_token) { described_class.new(valid_dpop_proof) }

    it 'converts a valid public key to OpenSSH format' do
      expect { dpop_token.send(:convert_public_key_to_openssh_key!, ssh_public_key) }.not_to raise_error
    end

    it 'raises an error if the public key cannot be parsed' do
      expect do
        dpop_token.send(:convert_public_key_to_openssh_key!,
          "invalid-ssh-key")
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to parse public key. bad data format")
    end
  end

  describe '#check_valid_kid!' do
    it 'does not raise an error for a valid KID' do
      dpop_token = described_class.new(valid_dpop_proof)
      expect { dpop_token.send(:check_valid_kid!) }.not_to raise_error
    end

    it 'raises an error for malformed KID' do
      fingerprint = "SHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug:ABCD"
      wrong_fingerprint_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk,
        openssl_private_key, ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(wrong_fingerprint_dpop_proof)

      expect do
        dpop_token.send(:check_valid_kid!)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Malformed fingerprint value in kid")
    end

    it 'raises an error for unsupported fingerprint algorithms' do
      fingerprint = "NOTSHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug"
      wrong_fingerprint_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk,
        openssl_private_key, ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(wrong_fingerprint_dpop_proof)

      expect do
        dpop_token.send(:check_valid_kid!)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unsupported fingerprint algorithm in kid")
    end
  end

  describe '#check_valid_jwk_kty!' do
    let(:dpop_token) { described_class.new(valid_dpop_proof) }
    let(:valid_jwk) { { "jwk" => { "kty" => "RSA" } } }
    let(:invalid_jwk) { { "jwk" => { "kty" => "ECDSA" } } }

    it 'does not raise an error for a valid JWK' do
      expect { dpop_token.send(:check_valid_jwk_kty!, valid_jwk) }.not_to raise_error
    end

    it 'raises an error for an invalid JWK' do
      expect do
        dpop_token.send(:check_valid_jwk_kty!,
          invalid_jwk)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: JWK algorithm must be RSA")
    end
  end

  describe '#validate_public_key_in_jwk!' do
    it 'does not raise an error for matching public keys' do
      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk, openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(dpop_proof)

      expect do
        dpop_token.send(:validate_public_key_in_jwk!, SSHData::PublicKey.parse_openssh(ssh_public_key).openssl,
          dpop_token.header)
      end.not_to raise_error
    end

    it 'raises an error for mismatched public keys' do
      invalid_jwk = {
        kty: "RSA",
        n: "invalid",
        e: Base64.urlsafe_encode64(openssl_private_key.e.to_s(2), padding: false)
      }

      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, public_key_in_jwk, openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(dpop_proof)

      expect do
        dpop_token.send(:validate_public_key_in_jwk!, openssl_private_key,
          invalid_jwk)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Failed to parse JWK")
    end
  end
end
