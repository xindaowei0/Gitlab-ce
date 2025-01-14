# frozen_string_literal: true

return unless EncryptionKey.table_exists?

# The EncryptionKey schema isn't up-to-date, don't try to populate any data yet as it could raise an error.
return if (EncryptionKey.attribute_names - EncryptionKey.columns_hash.keys).any?

# Create mew keys
existing_keys_fingerprints = Set.new
EncryptionKey.key_types.each_key do |key_type|
  next unless Rails.application.credentials.public_send(key_type).present?

  keys = Array(Rails.application.credentials.public_send(key_type))

  keys.each do |key|
    key_fingerprint = EncryptionKey.key_fingerprint(key_type: key_type, key: key)
    existing_keys_fingerprints.add(key_fingerprint)

    next if EncryptionKey.non_removed_key_exist?(key_type: key_type, key: key)

    Gitlab::AppLogger.info("Creating the key #{key_fingerprint} of type `#{key_type}`.")
    EncryptionKey.create!(
      fingerprint: key_fingerprint,
      key_type: key_type
    )
  end
end

# Delete missing keys
EncryptionKey.where.not(status: EncryptionKey::STATUSES[:removed]).where.not(fingerprint: existing_keys_fingerprints)
  .find_each do |key|
  if key.active?
    Gitlab::AppLogger.warn(
      "WARNING: The key with fingerprint #{key.fingerprint} has been deleted from `config/secrets.yml` but is still " \
        "in use. This can cause data unable to be decrypted.\nThe key will be marked as 'deleted' in the database " \
        "but it should be re-added to `config/secrets.yml` from a backup."
    )
  end

  key.remove!
end

# Activate the latest created key
EncryptionKey.key_types.each_key do |key_type|
  next if EncryptionKey.where(key_type: key_type, status: EncryptionKey::STATUSES[:active]).count > 0

  latest_created_key = EncryptionKey.latest_inactive_key_for_type(key_type)
  Gitlab::AppLogger.info(
    "Activating the key #{latest_created_key.fingerprint} of type `#{latest_created_key.key_type}`."
  )
  latest_created_key.activate!
end
