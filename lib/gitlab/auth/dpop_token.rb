# frozen_string_literal: true

# Demonstrated Proof of Possession (DPoP) is a mechanism to tie a user's
# Personal Access Token (PAT) to one of their signing keys.
#
# A DPoP Token is a signed JSON Web Token, and this class implements
# the logic to ensure a provided DPoP Token is well-formed and
# cryptographically signed.
#
# In this class:
#   - well-formed is defined as being a syntatically correct JWT that is
#   using supported values (e.g. supported algorithms).
#   - valid is defined as being cryptographically signed with a user's
#   active signing key. A user may have many active signing key's; it
#   must match one.
#
# All checks MUST raise an error if they fail:
#  - JWT errors will use JWT error classes & message (don't catch & re-raise)
#  - DPoP specific errors will use a DPoP error class
module Gitlab
  module Auth
    class DpopToken
      SUPPORTED_JWS_ALGORITHMS = {
        'ssh-rsa' => 'RS512'
      }.freeze
      SUPPORTED_TYPES = ['dpop+jwt'].freeze
      SUPPORTED_KEY_TYPES = ['RSA'].freeze
      SUPPORTED_PROOF_KEY_ID_HASHING_ALGORITHMS = ['SHA256'].freeze
      KID_DELIMETER = ':'

      attr_reader :token, :header, :payload

      def initialize(token:)
        @token = token

        @payload, @header = JWT.decode(
          token,
          nil, # we do not pass a key here as we are not checking the signature
          false # we are not verifying the signature or claims
        )
      rescue JWT::DecodeError => decode_error
        raise Gitlab::Auth::DpopValidationError, "Malformed JWT, unable to decode. #{decode_error.message}"
      end

      # A DPoP Token has a header containing metadata
      # Valid does not mean safe
      def unsafe_check_well_formed_header!
        # All comparisons should be case-sensitive, using secure comparison
        # See https://www.rfc-editor.org/rfc/rfc7515#section-4.1.1

        # Check header[typ] and header[kid]
        raise Gitlab::Auth::DpopValidationError, "Invalid typ value in JWT" unless header['typ'].casecmp?('dpop+jwt')
        raise Gitlab::Auth::DpopValidationError, "No kid in JWT, unable to fetch key" if header["kid"].nil?

        # Check header[alg] is one of SUPPORTED_JWS_ALGORITHMS.
        # Remove when support for ED25519 is added
        # This checks for 'alg' in the header and exits early
        unless header['alg'].casecmp?('RS512')
          raise Gitlab::Auth::DpopValidationError,
            "Currently only RSA keys are supported"
        end

        check_valid_kid!
        check_valid_jwk_kty!(header)
      end

      def validate_for_user_and_pat!(user, personal_access_token_plaintext)
        pat_belongs_to_user!(user, personal_access_token_plaintext)
        valid_for_user!(user)
        valid_access_token_hash_for!(personal_access_token_plaintext)
      end

      private

      def pat_belongs_to_user!(user, personal_access_token_plaintext)
        return if user.personal_access_tokens.find_by_token(personal_access_token_plaintext).present?

        raise Gitlab::Auth::DpopValidationError, "Personal access token does not belong to the requesting user"
      end

      # A user's public key is prefixed with its algorithm. This method
      # should return that algorithm, or raise if it can't.
      def algorithm_from_users_public_key!(key)
        algorithm = key.split(" ").first

        if algorithm.nil? || algorithm.empty?
          raise Gitlab::Auth::DpopValidationError, "Unable to extract algorithm from the public key"
        end

        algorithm
      end

      # Check that the DPoP is signed with a SSH key belonging to the user
      def valid_for_user!(user)
        user_public_key = signing_key_for_user!(user)

        algorithm = algorithm_for_dpop_validation(user_public_key)
        openssh_public_key = convert_public_key_to_openssh_key!(user_public_key)

        # Decode the JSON token again, this time with the key,
        # the expected algorthm, verifying all the timestamps, etc
        # Overwrites the attrs, in case .decode returns a different result
        # when verify is true.
        payload, header = JWT.decode(
          token,
          openssh_public_key,
          true,
          {
            required_claims: %w[exp ath iat],
            algorithm: algorithm,
            verify_iat: true
            # ...
          }
        )

        validate_public_key_in_jwk!(openssh_public_key, header)

        raise Gitlab::Auth::DpopValidationError, "Unable to decode JWT" if payload.nil? || header.nil?
      rescue JWT::DecodeError => decode_error
        raise Gitlab::Auth::DpopValidationError, "Unable to decode JWT. #{decode_error.message}"
      end

      def kid_fingerprint
        # Get a fingerprint from the header. We already checked the
        # algorithm in unsafe_check_well_formed_header!
        header["kid"]&.delete_prefix("SHA256:")
      end

      def check_valid_kid!
        # Check the format of header[kid] (ALGORITHM DELIMITER b64(HASH))
        kid_parts = header["kid"].split(KID_DELIMETER)
        raise Gitlab::Auth::DpopValidationError, "Malformed fingerprint value in kid" unless kid_parts.size == 2

        # Check kid_algorithm is supported
        kid_algorithm = kid_parts[0]
        return if kid_algorithm.casecmp?('SHA256')

        raise Gitlab::Auth::DpopValidationError, "Unsupported fingerprint algorithm in kid"
      end

      def signing_key_for_user!(user)
        # Gets a signing key from the user based on the fingerprint.
        fingerprint = kid_fingerprint

        key = user.keys.signing.find_by_fingerprint_sha256(fingerprint)&.key
        raise Gitlab::Auth::DpopValidationError, "No matching key found" unless key

        # Validate the signing key uses a supported algorithm.
        algorithm = algorithm_from_users_public_key!(key)

        return key if algorithm.casecmp?('ssh-rsa')

        raise Gitlab::Auth::DpopValidationError, "Currently only RSA keys are supported"
      end

      # Check that the DPoP contains a hash of the PAT being used.
      # Users can have multiple PATs, so we still need to check that
      # they created this DPoP for this particular PAT.
      def valid_access_token_hash_for!(personal_access_token_plaintext)
        expected_hash = Base64.urlsafe_encode64(
          Digest::SHA256.digest(personal_access_token_plaintext),
          padding: false
        )

        return if ActiveSupport::SecurityUtils.secure_compare(payload['ath'], expected_hash)

        raise Gitlab::Auth::DpopValidationError, "Incorrect access token hash in JWT"
      end

      def convert_public_key_to_openssh_key!(key)
        SSHData::PublicKey.parse_openssh(key).openssl
      rescue SSHData::DecodeError => decode_error
        raise Gitlab::Auth::DpopValidationError, "Unable to parse public key. #{decode_error.message}"
      end

      # Finds the algorithm from the public key to decode the JWT in
      # valid_for_user?
      def algorithm_for_dpop_validation(key)
        SUPPORTED_JWS_ALGORITHMS.each do |key_algorithm, jwt_algorithm|
          return jwt_algorithm if key.start_with?(key_algorithm)
        end

        nil
      end

      def check_valid_jwk_kty!(header)
        return if header.dig('jwk', 'kty').eql?('RSA')

        raise Gitlab::Auth::DpopValidationError, "JWK algorithm must be RSA"
      end

      def validate_public_key_in_jwk!(openssh_public_key, header)
        jwk = header["jwk"]
        raise Gitlab::Auth::DpopValidationError, "Failed to parse JWK: nil JWK" if jwk.nil?

        return if openssh_public_key.to_s == OpenSSL::PKey.read(JWT::JWK::RSA.import(jwk).public_key.to_pem).to_s

        raise Gitlab::Auth::DpopValidationError, "Failed to parse JWK: invalid JWK"
      end
    end
  end
end
