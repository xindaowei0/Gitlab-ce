# frozen_string_literal: true

module Authn
  module Passkey
    class DestroyService < BaseService
      attr_reader :passkey, :user, :current_user

      def initialize(current_user, user, passkey_id)
        @current_user = current_user
        @user = user
        @passkey = user.passkeys.find(passkey_id)
      end

      def execute
        passkey.destroy
      end
    end
  end
end

Webauthn::DestroyService.prepend_mod
