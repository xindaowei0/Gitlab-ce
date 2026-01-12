# frozen_string_literal: true

module Authn
  module IamService
    class JwtValidationService
      include Gitlab::Utils::StrongMemoize

      attr_reader :token_string

      CLOCK_SKEW_SECONDS = 30
      ALLOWED_ALGORITHMS = ['RS256'].freeze

      def initialize(token:)
        @token_string = token
        @retry_attempted = false
      end

      def execute
        return error_disabled unless Authn::Iam.enabled?

        payload = decode_and_validate!
        scopes = extract_scopes(payload)

        ServiceResponse.success(payload: { payload: payload, scopes: scopes })
      rescue Authn::IamService::JwksClient::JwksFetchFailedError, Authn::IamService::JwksClient::ConfigurationError => e
        error_response(e.message, :service_unavailable)
      rescue Authn::Tokens::IamOauthToken::Error => e
        log_validation_failure(e)
        error_response(e.message, :invalid_token)
      end

      private

      def decode_and_validate!
        payload, _ = JWT.decode(
          token_string,
          nil,
          true,
          decode_options
        )

        payload
      rescue JWT::ExpiredSignature
        raise Authn::Tokens::IamOauthToken::TokenExpiredError, 'Token has expired'
      rescue JWT::InvalidIssuerError
        raise Authn::Tokens::IamOauthToken::InvalidIssuerError, 'Invalid token issuer'
      rescue JWT::InvalidAudError
        raise Authn::Tokens::IamOauthToken::InvalidAudienceError, 'Invalid token audience'
      rescue JWT::VerificationError => e
        handle_verification_error(e)
      rescue JWT::DecodeError => e
        raise Authn::Tokens::IamOauthToken::MalformedTokenError, "Invalid token format: #{e.message}"
      end

      # TODO: Potential DoS vector - refresh_keys is called for ANY verification failure, not just key rotation.
      # Explore using ruby-jwt's jwks lambda with `kid_not_found` option to refresh only when kid is missing.
      def handle_verification_error(error)
        if @retry_attempted
          raise Authn::Tokens::IamOauthToken::InvalidSignatureError,
            "Signature verification failed: #{error.message}"
        end

        @retry_attempted = true
        jwks_client.refresh_keys
        decode_and_validate!
      end

      def decode_options
        {
          algorithms: ALLOWED_ALGORITHMS,
          jwks: jwks_client.fetch_keys,
          required_claims: %w[sub jti exp iat iss aud scope],
          verify_iss: true,
          iss: Authn::Iam.issuer,
          verify_aud: true,
          aud: Authn::Iam.audience,
          verify_iat: true,
          verify_exp: true,
          leeway: CLOCK_SKEW_SECONDS
        }
      end

      def extract_scopes(payload)
        return [] if payload['scope'].blank?

        Array(payload['scope']).flat_map(&:split)
      end

      def jwks_client
        Authn::IamService::JwksClient.new
      end
      strong_memoize_attr :jwks_client

      def log_validation_failure(error)
        Gitlab::AuthLogger.warn(
          message: 'IAM JWT validation failed',
          error_message: error.message
        )
      end

      def error_disabled
        ServiceResponse.error(message: 'IAM JWT authentication is disabled', reason: :disabled)
      end

      def error_response(message, reason)
        ServiceResponse.error(message: message, reason: reason)
      end
    end
  end
end
