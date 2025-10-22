# frozen_string_literal: true

module Authn
  module Passkey
    class RegisterService < BaseService
      def initialize(user, params, challenge)
        @user = user
        @params = params
        @challenge = challenge
      end

      def execute
        registration = WebauthnRegistration.new

        begin
          passkey_credential = WebAuthn::Credential.from_create(Gitlab::Json.parse(@params[:device_response]))
          passkey_credential.verify(@challenge)

          @passkey_credential = passkey_credential

          registration.update(
            credential_xid: Base64.strict_encode64(@passkey_credential.raw_id),
            public_key: @passkey_credential.public_key,
            counter: @passkey_credential.sign_count,
            name: @params[:name],
            user: @user,
            authentication_mode: :passwordless,
            passkey_eligible: true,
            last_used_at: Time.current
          )
        rescue JSON::ParserError
          registration.errors.add(:base, _('Your WebAuthn device did not send a valid JSON response.'))
        rescue WebAuthn::Error => e
          registration.errors.add(:base, e.message)
        end

        registration
      end
    end
  end
end
