# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- following the same structure as other services

module Auth
  class DpopAuthenticationService < BaseService
    include Gitlab::Utils::StrongMemoize

    SUPPORTED_ALGOS = {
      'ssh-rsa' => 'RS512'
    }.freeze

    def initialize(user, dpop, pat)
      @user = user
      @dpop = dpop
      @pat = pat
    end

    def execute
      return unless @user
      return unless dpop_enabled?
      return unless @pat

      validate_dpop_header_count

      key = find_key_from_dpop_proof
      validate_dpop_proof!(key)
    end

    private

    def dpop_enabled?
      Feature.enabled?(:dpop_authentication, @user, type: :beta) && @user.dpop_enabled
    end

    def find_key_from_dpop_proof
      header = get_header_from_token
      validate_header!(header)

      key = @user.keys.signing.find_by_fingerprint_sha256(header["kid"]&.delete_prefix("SHA256:"))&.key
      raise Gitlab::Auth::DpopValidationError, "No matching key found" unless key

      # remove when support for ED25519 is added
      # this checks if somehow the matching key is not RSA
      # even if the alg in header says it is
      validate_key_algo!(key)

      key
    end

    def get_header_from_token
      decoded_token = JWT.decode(@dpop, '', false)
      decoded_token[1]
    rescue JWT::DecodeError => decode_error
      raise Gitlab::Auth::DpopValidationError, "Malformed JWT, unable to decode. #{decode_error.message}"
    end

    def validate_header!(header)
      raise Gitlab::Auth::DpopValidationError, "No kid in JWT, unable to fetch key" if header["kid"].nil?

      algo = header['alg']

      # remove when support for ED25519 is added
      # this checks for 'alg' in the header and exits early
      unless algo.casecmp('RS512') == 0
        raise Gitlab::Auth::DpopValidationError,
          "Currently only RSA keys are supported"
      end

      return if header["kid"].split(":").length == 2

      raise Gitlab::Auth::DpopValidationError, "Malformed fingerprint value in kid"
    end

    def validate_key_algo!(key)
      algo = key.split(" ")[0]

      return if algo.casecmp('ssh-rsa') == 0

      raise Gitlab::Auth::DpopValidationError, "Currently only RSA keys are supported"
    end

    def validate_dpop_proof!(key)
      selected_algorithm = get_dpop_algorithm(key)

      raise Gitlab::Auth::DpopValidationError, "None algorithm is not supported" if selected_algorithm.nil?

      public_key = public_key(key)
      decoded_token = decode_token(public_key, selected_algorithm)

      validate_decoded_token!(decoded_token)
      validate_key_type!(public_key, decoded_token)
    end

    def public_key(key)
      SSHData::PublicKey.parse_openssh(key).openssl
    rescue SSHData::DecodeError => decode_error
      raise Gitlab::Auth::DpopValidationError, "Unable to parse public key. #{decode_error.message}"
    end

    def decode_token(public_key, selected_algorithm)
      JWT.decode(@dpop, public_key, true,
        { required_claims: %w[exp ath iat], algorithm: selected_algorithm, verify_iat: true })
    rescue JWT::ExpiredSignature
      raise Gitlab::Auth::DpopValidationError, "Signature expired"
    rescue JWT::InvalidIatError
      raise Gitlab::Auth::DpopValidationError, "Invalid IAT value"
    rescue JWT::MissingRequiredClaim => decode_error
      raise Gitlab::Auth::DpopValidationError, decode_error.message
    rescue StandardError => decode_error
      raise Gitlab::Auth::DpopValidationError, "Unable to decode JWT. #{decode_error.message}"
    end

    def get_dpop_algorithm(key)
      SUPPORTED_ALGOS.each do |key_algorithm, jwt_algorithm|
        return jwt_algorithm if key.start_with?(key_algorithm)
      end

      nil
    end

    def validate_decoded_token!(decoded_token)
      raise Gitlab::Auth::DpopValidationError, "Unable to decode JWT" if decoded_token.nil?
      raise Gitlab::Auth::DpopValidationError, "Invalid typ value in JWT" unless decoded_token[1]["typ"] == 'dpop+jwt'

      validate_ath!(decoded_token)
    end

    def validate_ath!(decoded_token)
      return if decoded_token[0]["ath"] == Base64.urlsafe_encode64(Digest::SHA256.digest(@pat), padding: false)

      raise Gitlab::Auth::DpopValidationError, "Incorrect access token hash in JWT"
    end

    def validate_key_type!(public_key, decoded_token)
      jwk = decoded_token[1]["jwk"]
      raise Gitlab::Auth::DpopValidationError, "Failed to parse JWK" if jwk.nil?

      kty = jwk["kty"]
      raise Gitlab::Auth::DpopValidationError, "No key type in JWK" if kty.nil?

      raise Gitlab::Auth::DpopValidationError, "Unknown algorithm in JWK" unless kty == "RSA"
      return if public_key.to_s == OpenSSL::PKey.read(JWT::JWK::RSA.import(jwk).public_key.to_pem).to_s

      raise Gitlab::Auth::DpopValidationError, "Failed to parse JWK"
    end

    def validate_dpop_header_count
      # check if there are 2 dpop headers &&
      # check if there are 2 JWTs in dpop header value
      raise Gitlab::Auth::DpopValidationError, "No DPoP header in request" unless @dpop

      return if @dpop.split(",").count == 1 && @dpop.split(" ").count == 1

      raise Gitlab::Auth::DpopValidationError, "Only 1 DPoP header is allowed in request"
    end
  end
end
# rubocop:enable Gitlab/BoundedContexts
