# frozen_string_literal: true

ActiveRecord::Encryption.configure(
  primary_key: Rails.application.credentials.dig(:active_record_encryption, :primary_key),
  deterministic_key: Rails.application.credentials.dig(:active_record_encryption, :deterministic_key),
  key_derivation_salt: Rails.application.credentials.dig(:active_record_encryption, :key_derivation_salt),
  store_key_references: true
)
