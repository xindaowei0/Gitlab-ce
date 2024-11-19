# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::DpopToken, feature_category: :system_access do
  include Auth::DpopTokenHelper

  let_it_be(:user, freeze: true) { create(:user) }
  let_it_be(:personal_access_token, freeze: true) { create(:personal_access_token, user: user) }

  let(:valid_dpop_proof) { generate_valid_dpop_proof_for(user) }

  before do
    user.user_preference.update!(dpop_enabled: true)
  end

  describe '#initialize' do
    context 'when the token is valid' do
      it 'initializes with valid token' do
        expect { described_class.new(token: valid_dpop_proof.proof) }.not_to raise_error
      end
    end

    context 'when the token is invalid' do
      let(:invalid_token) { "this_is_obviously_not_a_valid_jwt" }

      it 'raises DpopValidationError' do
        expect do
          described_class.new(token: invalid_token)
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: Malformed JWT, unable to decode. Not enough or too many segments")
      end
    end

    context 'when the token is nil' do
      it 'raises ArgumentError' do
        expect do
          described_class.new(token: nil)
        end.to raise_error(Gitlab::Auth::DpopValidationError,
          "DPoP validation error: Malformed JWT, unable to decode. Nil JSON web token")
      end
    end
  end

  describe '#unsafe_check_well_formed_header!' do
    it 'does not raise an error for well-formed header' do
      dpop_token = described_class.new(token: valid_dpop_proof.proof)
      expect(dpop_token.unsafe_check_well_formed_header!).to be_nil
    end

    it 'raises DpopValidationError for invalid typ' do
      invalid_typ_dpop_proof = create_dpop_proof("RS512", "dpop+jwt+invalid",
        valid_dpop_proof.fingerprint, valid_dpop_proof.public_key_in_jwk,
        valid_dpop_proof.openssl_private_key, ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: invalid_typ_dpop_proof)

      expect do
        dpop_token.unsafe_check_well_formed_header!
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Invalid typ value in JWT")
    end

    it 'raises DpopValidationError when kid is missing' do
      fingerprint = ""
      missing_kid_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, valid_dpop_proof.public_key_in_jwk,
        valid_dpop_proof.openssl_private_key, ath: generate_ath(personal_access_token))

      dpop_token = described_class.new(token: missing_kid_dpop_proof)
      expect do
        dpop_token.unsafe_check_well_formed_header!
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: No kid in JWT, unable to fetch key")
    end

    it 'raises DpopValidationError for unsupported algorithms' do
      dpop_proof = create_dpop_proof("RS256", "dpop+jwt", valid_dpop_proof.fingerprint,
        valid_dpop_proof.public_key_in_jwk, valid_dpop_proof.openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: dpop_proof)

      expect do
        dpop_token.unsafe_check_well_formed_header!
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Currently only RSA keys are supported")
    end
  end

  describe '#validate_for_user_and_pat!' do
    let(:dpop_token) { described_class.new(token: valid_dpop_proof.proof) }
    let(:plaintext_pat) { personal_access_token.token }

    it 'does not raise an error for valid user and PAT' do
      expect { dpop_token.validate_for_user_and_pat!(user, plaintext_pat) }.not_to raise_error
    end
  end

  describe '#pat_belongs_to_user!!' do
    let(:dpop_token) { described_class.new(token: valid_dpop_proof.proof) }
    let(:plaintext_pat) { personal_access_token.token }

    it 'does not raise an error PAT belonging to the user' do
      expect { dpop_token.send(:pat_belongs_to_user!, user, plaintext_pat) }.not_to raise_error
    end

    it 'raises an error if the PAT does not belong to the user' do
      expect do
        dpop_token.send(:pat_belongs_to_user!,
          user, "gl-thisisnottheuserspat")
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Personal access token does not belong to the requesting user")
    end
  end

  describe '#algorithm_from_users_public_key!' do
    let(:dpop_token) { described_class.new(token: valid_dpop_proof.proof) }

    it 'returns the algorithm from the public key' do
      expect(dpop_token.send(:algorithm_from_users_public_key!, valid_dpop_proof.ssh_public_key)).to eq('ssh-rsa')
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
      dpop_token = described_class.new(token: valid_dpop_proof.proof)
      expect { dpop_token.send(:valid_for_user!, user) }.not_to raise_error
    end

    it 'raises an error for JWT with expired signature' do
      expired_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", valid_dpop_proof.fingerprint,
        valid_dpop_proof.public_key_in_jwk, valid_dpop_proof.openssl_private_key,
        ath: generate_ath(personal_access_token), exp: Time.now.to_i - 300)
      dpop_token = described_class.new(token: expired_dpop_proof)

      expect do
        dpop_token.send(:valid_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to decode JWT. Signature has expired")
    end

    it 'raises an error for JWT with missing claim' do
      expired_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", valid_dpop_proof.fingerprint,
        valid_dpop_proof.public_key_in_jwk, valid_dpop_proof.openssl_private_key,
        ath: generate_ath(personal_access_token), exp: "")
      dpop_token = described_class.new(token: expired_dpop_proof)

      expect do
        dpop_token.send(:valid_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unable to decode JWT. Missing required claim exp")
    end
  end

  describe '#signing_key_for_user!' do
    it 'returns key when matching key is found' do
      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", valid_dpop_proof.fingerprint,
        valid_dpop_proof.public_key_in_jwk, valid_dpop_proof.openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: dpop_proof)

      expect(dpop_token.send(:signing_key_for_user!, user)).to eq(valid_dpop_proof.ssh_public_key)
    end

    it 'raises an error if no matching key is found' do
      # change the fingerprint value of the user's SSH key
      fingerprint = "SHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug"
      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint, valid_dpop_proof.public_key_in_jwk,
        valid_dpop_proof.openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: dpop_proof)

      expect do
        dpop_token.send(:signing_key_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: No matching key found")
    end

    it 'raises an error for unsupported algorithms' do
      dpop_token = described_class.new(token: valid_dpop_proof.proof)

      allow(dpop_token).to receive(:algorithm_from_users_public_key!).and_return('not-ssh-rsa')
      expect do
        dpop_token.send(:signing_key_for_user!,
          user)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Currently only RSA keys are supported")
    end
  end

  describe '#valid_access_token_hash_for!' do
    let(:dpop_token) { described_class.new(token: valid_dpop_proof.proof) }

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
    let(:dpop_token) { described_class.new(token: valid_dpop_proof.proof) }

    it 'converts a valid public key to OpenSSH format' do
      expect do
        dpop_token.send(:convert_public_key_to_openssh_key!, valid_dpop_proof.ssh_public_key)
      end.not_to raise_error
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
      dpop_token = described_class.new(token: valid_dpop_proof.proof)
      expect { dpop_token.send(:check_valid_kid!) }.not_to raise_error
    end

    it 'raises an error for malformed KID' do
      fingerprint = "SHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug:ABCD"
      wrong_fingerprint_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint,
        valid_dpop_proof.public_key_in_jwk,
        valid_dpop_proof.openssl_private_key, ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: wrong_fingerprint_dpop_proof)

      expect do
        dpop_token.send(:check_valid_kid!)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Malformed fingerprint value in kid")
    end

    it 'raises an error for unsupported fingerprint algorithms' do
      fingerprint = "NOTSHA256:DiKyMUXG3A4RmLVsgMDQEt0XrxFgYOdvqo/Penwl2Ug"
      wrong_fingerprint_dpop_proof = create_dpop_proof("RS512", "dpop+jwt", fingerprint,
        valid_dpop_proof.public_key_in_jwk,
        valid_dpop_proof.openssl_private_key, ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: wrong_fingerprint_dpop_proof)

      expect do
        dpop_token.send(:check_valid_kid!)
      end.to raise_error(Gitlab::Auth::DpopValidationError,
        "DPoP validation error: Unsupported fingerprint algorithm in kid")
    end
  end

  describe '#check_valid_jwk_kty!' do
    let(:dpop_token) { described_class.new(token: valid_dpop_proof.proof) }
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
      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", valid_dpop_proof.fingerprint,
        valid_dpop_proof.public_key_in_jwk, valid_dpop_proof.openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: dpop_proof)

      expect do
        dpop_token.send(:validate_public_key_in_jwk!,
          SSHData::PublicKey.parse_openssh(valid_dpop_proof.ssh_public_key).openssl,
          dpop_token.header)
      end.not_to raise_error
    end

    it 'raises an error for mismatched public keys' do
      header_wtih_invalid_jwk = {
        "jwk" => {
          kty: "RSA",
          n: "invalid",
          e: Base64.urlsafe_encode64(valid_dpop_proof.openssl_private_key.e.to_s(2), padding: false)
        }
      }

      dpop_proof = create_dpop_proof("RS512", "dpop+jwt", valid_dpop_proof.fingerprint,
        valid_dpop_proof.public_key_in_jwk, valid_dpop_proof.openssl_private_key,
        ath: generate_ath(personal_access_token))
      dpop_token = described_class.new(token: dpop_proof)

      expect do
        dpop_token.send(:validate_public_key_in_jwk!, valid_dpop_proof.openssl_private_key,
          header_wtih_invalid_jwk)
      end.to raise_error(Gitlab::Auth::DpopValidationError, "DPoP validation error: Failed to parse JWK: invalid JWK")
    end
  end
end
