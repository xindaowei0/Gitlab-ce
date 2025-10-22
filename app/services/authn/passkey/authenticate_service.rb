# frozen_string_literal: true

# Handles passwordless authentication with passkeys, specifically on the sign_in page.
#
module Authn
  module Passkey
    class AuthenticateService < BaseService
      def initialize(device_response, challenge)
        @device_response = device_response
        @challenge = challenge
      end

      def execute
        parsed_device_response = Gitlab::Json.parse(@device_response)

        passkey_credential = WebAuthn::Credential.from_get(parsed_device_response)
        encoded_raw_id = Base64.strict_encode64(passkey_credential.raw_id)
        stored_passkey_credential = find_matching_credential_xid(encoded_raw_id)

        encoder = WebAuthn.configuration.encoder

        if stored_passkey_credential &&
            validate_passkey_credential(passkey_credential) &&
            verify_passkey_credential(passkey_credential, stored_passkey_credential, @challenge, encoder)

          stored_passkey_credential.update!(
            counter: passkey_credential.sign_count,
            last_used_at: Time.current
          )

          return find_matching_user_with_passkey(stored_passkey_credential)
        end

        false
      rescue JSON::ParserError, WebAuthn::SignCountVerificationError, WebAuthn::Error, ActiveRecord::RecordNotFound
        false
      end

      private

      def find_matching_credential_xid(possible_user_passkey_credential_xid)
        WebauthnRegistration.passkey.find_by_credential_xid(possible_user_passkey_credential_xid)
      end

      def find_matching_user_with_passkey(existing_credential_xid)
        User.find(existing_credential_xid.user_id)
      end

      def validate_passkey_credential(passkey_credential)
        passkey_credential.type == WebAuthn::TYPE_PUBLIC_KEY &&
          passkey_credential.raw_id && passkey_credential.id &&
          passkey_credential.raw_id == WebAuthn.standard_encoder.decode(passkey_credential.id)
      end

      def verify_passkey_credential(passkey_credential, stored_credential, challenge, encoder)
        passkey_credential.response.verify(
          encoder.decode(challenge),
          public_key: encoder.decode(stored_credential.public_key),
          sign_count: stored_credential.counter,
          rp_id: URI(WebAuthn.configuration.origin).host
        )
      end
    end
  end
end
