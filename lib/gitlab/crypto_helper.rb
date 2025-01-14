# frozen_string_literal: true

module Gitlab
  module CryptoHelper
    extend self

    AES256_GCM_OPTIONS = {
      algorithm: 'aes-256-gcm',
      key: EncryptionKey.current_db_key_base_encryption_key
    }.freeze

    AES256_GCM_IV_STATIC = Settings.attr_encrypted_db_key_base_12

    def sha256(value)
      salt = Settings.attr_encrypted_db_key_base_truncated
      ::Digest::SHA256.base64digest("#{value}#{salt}")
    end

    def aes256_gcm_encrypt(value, nonce: AES256_GCM_IV_STATIC)
      encrypted_token = Encryptor.encrypt(AES256_GCM_OPTIONS.merge(value: value, iv: nonce))
      Base64.strict_encode64(encrypted_token)
    end

    def aes256_gcm_decrypt(value, nonce: AES256_GCM_IV_STATIC, owner_record: nil)
      return unless value

      encrypted_token = Base64.decode64(value)

      # Try to decrypt with all keys, from oldest to newest
      keys = EncryptionKey.current_db_key_base_decryption_keys(owner_record)
      keys.with_index do |key, index|
        return Encryptor.decrypt( # rubocop:disable Cop/AvoidReturnFromBlocks -- next doesn't work the same here
          AES256_GCM_OPTIONS.merge(value: encrypted_token, key: key, iv: nonce)
        )
      rescue OpenSSL::Cipher::CipherError
        raise if index == keys.length - 1
      end
    end
  end
end
