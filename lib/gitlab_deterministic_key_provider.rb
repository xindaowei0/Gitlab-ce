# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- Not sure yet
# rubocop:disable Gitlab/NamespacedClass -- Not sure yet
class GitlabDeterministicKeyProvider < GitlabPrimaryKeyProvider
  KEY_TYPE = :active_record_encryption_deterministic_key
  DEFAULT_KEYS = ActiveRecord::Encryption.config.deterministic_key
end
# rubocop:enable Gitlab/BoundedContexts
# rubocop:enable Gitlab/NamespacedClass
