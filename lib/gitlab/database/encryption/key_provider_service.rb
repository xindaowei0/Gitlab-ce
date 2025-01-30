# frozen_string_literal: true

module Gitlab
  module Database
    module Encryption
      class KeyProviderService
        KeyProviderWrapper = Struct.new(:klass, :raw_keys_proc, :wrap_keys?) do
          def keys
            if wrap_keys?
              raw_keys_proc.call.collect { |key| ActiveRecord::Encryption::Key.new(key) }
            else
              raw_keys_proc.call
            end
          end
        end

        KEY_PROVIDER_WRAPPERS = {
          db_key_base: KeyProviderWrapper.new(
            ActiveRecord::Encryption::KeyProvider, -> { Settings.db_key_base_keys }, true
          ),
          db_key_base_32: KeyProviderWrapper.new(
            ActiveRecord::Encryption::KeyProvider, -> { Settings.db_key_base_keys_32_bytes }, true
          ),
          db_key_base_truncated: KeyProviderWrapper.new(
            ActiveRecord::Encryption::KeyProvider, -> { Settings.db_key_base_keys_truncated }, true
          ),
          active_record_encryption_primary_key: KeyProviderWrapper.new(
            ActiveRecord::Encryption::DerivedSecretKeyProvider,
            -> { ActiveRecord::Encryption.config.primary_key },
            false
          ),
          active_record_encryption_deterministic_key: KeyProviderWrapper.new(
            ActiveRecord::Encryption::DerivedSecretKeyProvider,
            -> { ActiveRecord::Encryption.config.deterministic_key },
            false
          )
        }.freeze

        def initialize(key_type = nil, key_provider: nil)
          @key_type = key_type&.to_sym
          @key_provider = key_provider
        end

        delegate :encryption_key, to: :key_provider

        def key_provider
          @key_provider ||= begin
            key_provider_builder = KEY_PROVIDER_WRAPPERS.fetch(@key_type)
            key_provider_builder.klass.new(key_provider_builder.keys)
          end
        end

        def decryption_keys(encrypted_message_or_record = ActiveRecord::Encryption::Message.new)
          encrypted_message =
            if encrypted_message_or_record.respond_to?(:encryption_key_id)
              encryption_key = EncryptionKey.find_by_id(encrypted_message_or_record.encryption_key_id)

              if encryption_key
                ActiveRecord::Encryption::Message.new(
                  headers: { encrypted_data_key_id: encryption_key.fingerprint }
                )
              else
                ActiveRecord::Encryption::Message.new
              end
            elsif encrypted_message_or_record.is_a?(ActiveRecord::Encryption::Message)
              encrypted_message_or_record
            else
              ActiveRecord::Encryption::Message.new
            end

          key_provider.decryption_keys(encrypted_message)
        end
      end
    end
  end
end
