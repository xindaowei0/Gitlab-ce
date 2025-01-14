# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- Not sure yet
# rubocop:disable Gitlab/NamespacedClass -- Not sure yet
class GitlabPrimaryKeyProvider < ActiveRecord::Encryption::DerivedSecretKeyProvider
  KEY_TYPE = :active_record_encryption_primary_key
  DEFAULT_KEYS = ActiveRecord::Encryption.config.primary_key

  def initialize(passwords = nil)
    if passwords.nil?
      fingerprints = EncryptionKey.active_keys_fingerprints_for_type(key_type)
      passwords = DEFAULT_KEYS.select do |key|
        fingerprints.include?(EncryptionKey.key_fingerprint(key_type: :active_record_encryption_primary_key, key: key))
      end
    end

    super
  end

  def last_key_fingerprint
    @keys.last.id
  end

  # TODO: Cache
  def current_key_fingerprint
    EncryptionKey.latest_active_key_for_type(KEY_TYPE).fingerprint
  end

  def encryption_key
    fingerprint = current_key_fingerprint
    @encryption_key ||= @keys.find do |key|
      key.id == fingerprint
    end

    return unless @encryption_key

    @encryption_key.tap do |key|
      key.public_tags.encrypted_data_key_id = key.id if ActiveRecord::Encryption.config.store_key_references
    end
  end
end
# rubocop:enable Gitlab/BoundedContexts
# rubocop:enable Gitlab/NamespacedClass
