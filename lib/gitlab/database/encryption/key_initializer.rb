# frozen_string_literal: true

module Gitlab
  module Database
    module Encryption
      class KeyInitializer
        def self.secrets_file_key_fingerprints_per_key_type
          @secrets_file_key_fingerprints_per_key_type ||=
            EncryptionKey.key_types.keys.map(&:to_sym).index_with do |key_type|
              Gitlab::Database::Encryption::KeyProviderService.new(key_type).decryption_keys.map(&:id)
            end
        end

        def self.populate!
          EncryptionKey.create_new_keys!(secrets_file_key_fingerprints_per_key_type)
          EncryptionKey.remove_missing_keys!(secrets_file_key_fingerprints_per_key_type.values.flatten)
        end

        def initialize(key_type)
          @key_type = key_type.to_sym
        end
      end
    end
  end
end
