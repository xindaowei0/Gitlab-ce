# frozen_string_literal: true

module Authn
  module IamService
    class JwtValidationService
      include Gitlab::Utils::StrongMemoize

      HeaderValidationError = Class.new(JWT::DecodeError)

      CLOCK_SKEW_SECONDS = 30
      ALLOWED_HEADERS = %w[alg kid typ].freeze
      ALLOWED_ALGORITHM = 'RS256'

      def initialize(token:)
        @token_string = token
      end

      def execute
        unless iam_config.enabled
          Gitlab::AuthLogger.info(
            message: 'IAM JWT authentication attempt when disabled',
            reason: :disabled
          )
          return ServiceResponse.error(message: 'IAM JWT authentication is disabled', reason: :disabled)
        end

        jwt_payload = decode_and_validate_token

        ServiceResponse.success(payload: { jwt_payload: jwt_payload })
      rescue JwksClient::JwksFetchFailedError, JwksClient::ConfigurationError => e
        ServiceResponse.error(message: e.message, reason: :service_unavailable)
      rescue JwksClient::KeyNotFoundError => e
        handle_validation_error("Signing key not found: #{e.message}")
      rescue JWT::DecodeError => e
        handle_validation_error(jwt_error_to_message(e))
      end

      private

      def decode_and_validate_token
        encoded_token = JWT::EncodedToken.new(@token_string)

        # Validate headers before any operation
        validate_header!(encoded_token.header)
        verify_signature!(encoded_token)
        verify_claims!(encoded_token)

        encoded_token.payload
      end

      def validate_header!(header)
        errors = []

        extra_headers = header.keys - ALLOWED_HEADERS
        errors << "forbidden headers: #{extra_headers.join(', ')}" if extra_headers.any?
        errors << "invalid algorithm: #{header['alg']}" unless header['alg'] == ALLOWED_ALGORITHM
        errors << 'missing key identifier' if header['kid'].blank?

        raise HeaderValidationError, "Invalid token headers: #{errors.to_sentence}." if errors.any?
      end

      def verify_signature!(encoded_token)
        public_key = jwks_client.fetch_key_by_kid(encoded_token.header['kid'])
        encoded_token.verify_signature!(algorithm: ALLOWED_ALGORITHM, key: public_key)
      end

      def verify_claims!(encoded_token)
        encoded_token.verify_claims!(
          exp: { leeway: CLOCK_SKEW_SECONDS },
          iat: { leeway: CLOCK_SKEW_SECONDS },
          iss: iam_config.url,
          aud: iam_config.audience,
          required: %w[sub jti exp iat iss aud scope]
        )
      end

      def jwt_error_to_message(error)
        case error
        when HeaderValidationError then error.message
        when JWT::ExpiredSignature then 'Token has expired'
        when JWT::InvalidIatError then 'Invalid token issue time'
        when JWT::InvalidIssuerError then 'Invalid token issuer'
        when JWT::InvalidAudError then 'Invalid token audience'
        when JWT::VerificationError then "Signature verification failed: #{error.message}"
        else "Invalid token format: #{error.message}"
        end
      end

      def handle_validation_error(error_message)
        Gitlab::AuthLogger.warn(
          message: 'IAM JWT validation failed',
          error_message: error_message
        )

        ServiceResponse.error(message: error_message, reason: :invalid_token)
      end

      def iam_config
        Gitlab.config.authn.iam_service
      end

      def jwks_client
        Authn::IamService::JwksClient.new
      end
      strong_memoize_attr :jwks_client
    end
  end
end
