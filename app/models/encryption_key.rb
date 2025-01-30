# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- Not sure yet
# rubocop:disable Gitlab/NamespacedClass -- Not sure yet
class EncryptionKey < ApplicationRecord
  validates :key_type, :fingerprint, presence: true

  enum :key_type, {
    db_key_base: 0,
    db_key_base_32: 1,
    db_key_base_truncated: 2,
    active_record_encryption_primary_key: 3,
    active_record_encryption_deterministic_key: 4
  }

  UnknownKeyType = Class.new(StandardError)

  scope :not_removed, -> { where(removed_at: nil) }
  scope :for_key_type, ->(key_type) { where(key_type: key_type) }

  def self.create_new_keys!(secrets_file_key_fingerprints_per_key_type)
    secrets_file_key_fingerprints_per_key_type.each do |key_type, secrets_file_key_fingerprints|
      in_db_fingerprints = not_removed.where(key_type: key_type).limit(100).pluck(:fingerprint)

      (secrets_file_key_fingerprints - in_db_fingerprints).each do |key_fingerprint|
        Gitlab::AppLogger.info("Creating the key `#{key_fingerprint}` of type `#{key_type}`.")
        create!(
          fingerprint: key_fingerprint,
          key_type: key_type
        )
      end
    end
  end

  def self.remove_missing_keys!(secrets_file_key_fingerprints)
    not_removed.where.not(fingerprint: secrets_file_key_fingerprints)
      .find_each do |key|
      if key.still_used?
        Gitlab::AppLogger.warn(
          "WARNING: The key with fingerprint `#{key.fingerprint}` has been deleted from `config/secrets.yml` but is " \
            "still in use. This can cause data unable to be decrypted.\nThe key will be marked as 'deleted' in the " \
            "database but it should be re-added to `config/secrets.yml` from a backup."
        )
      end

      key.touch(:removed_at)
    end
  end

  # TODO
  def still_used?
    false
  end
end
# rubocop:enable Gitlab/BoundedContexts
# rubocop:enable Gitlab/NamespacedClass
