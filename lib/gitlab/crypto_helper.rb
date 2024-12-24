# frozen_string_literal: true

module Gitlab
  module CryptoHelper
    extend self

    ENCRYPTION_KEY = Settings.attr_encrypted_db_key_base_32

    AES256_GCM_OPTIONS = {
      algorithm: 'aes-256-gcm',
      key: ENCRYPTION_KEY
    }.freeze

    AES256_GCM_IV_STATIC = Settings.attr_encrypted_db_key_base_12

    # https://github.com/rails/rails/blob/v7.0.8.6/activerecord/lib/active_record/encryption/key.rb#L24
    def key_id(secret = ENCRYPTION_KEY)
      Digest::SHA1.hexdigest(secret).first(4) # rubocop:disable Fips/SHA1 -- This matches ActiveRecord::Encryption method
    end

    def sha256(value)
      salt = Settings.attr_encrypted_db_key_base_truncated
      ::Digest::SHA256.base64digest("#{value}#{salt}")
    end

    def aes256_gcm_encrypt(value, nonce: AES256_GCM_IV_STATIC)
      encrypted_token = Encryptor.encrypt(AES256_GCM_OPTIONS.merge(value: value, iv: nonce))
      Base64.strict_encode64(encrypted_token)
    end

    def aes256_gcm_decrypt(value, nonce: AES256_GCM_IV_STATIC)
      return unless value

      encrypted_token = Base64.decode64(value)
      Encryptor.decrypt(AES256_GCM_OPTIONS.merge(value: encrypted_token, iv: nonce))
    end
  end
end
