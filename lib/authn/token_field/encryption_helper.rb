# frozen_string_literal: true

module Authn
  module TokenField
    class EncryptionHelper
      DYNAMIC_NONCE_IDENTIFIER = "|"
      NONCE_SIZE = 12

      def self.decrypt_token(token, owner_record: nil)
        return unless token

        # The pattern of the token is "#{DYNAMIC_NONCE_IDENTIFIER}#{token}#{iv_of_12_characters}"
        if token.start_with?(DYNAMIC_NONCE_IDENTIFIER) && token.size > NONCE_SIZE + DYNAMIC_NONCE_IDENTIFIER.size
          token_to_decrypt = token[1...-NONCE_SIZE]
          iv = token[-NONCE_SIZE..]

          Gitlab::CryptoHelper.aes256_gcm_decrypt(token_to_decrypt, nonce: iv, owner_record: owner_record)
        else
          Gitlab::CryptoHelper.aes256_gcm_decrypt(token, owner_record: owner_record)
        end
      end

      def self.encrypt_token(plaintext_token)
        iv = ::Digest::SHA256.hexdigest(plaintext_token).bytes.take(NONCE_SIZE).pack('c*') # rubocop:disable CodeReuse/ActiveRecord: -- This is Array#take.
        token = Gitlab::CryptoHelper.aes256_gcm_encrypt(plaintext_token, nonce: iv)
        "#{DYNAMIC_NONCE_IDENTIFIER}#{token}#{iv}"
      end
    end
  end
end
