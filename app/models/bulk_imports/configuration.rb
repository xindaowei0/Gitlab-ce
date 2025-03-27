# frozen_string_literal: true

# Stores the authentication data required to access another GitLab instance on
# behalf of a user, to import Groups and Projects directly from that instance.
class BulkImports::Configuration < ApplicationRecord
  self.table_name = 'bulk_import_configurations'

  belongs_to :bulk_import, inverse_of: :configuration, optional: false

  validates :url, :access_token, length: { maximum: 255 }, presence: true, unless: :offline?
  validates :url, public_url: { schemes: %w[http https], enforce_sanitization: true, ascii_only: true },
    allow_nil: true

  # TODO: Validate credentials based on provider?

  attr_encrypted :url,
    key: Settings.attr_encrypted_db_key_base_32,
    mode: :per_attribute_iv,
    algorithm: 'aes-256-gcm'
  attr_encrypted :access_token,
    key: Settings.attr_encrypted_db_key_base_32,
    mode: :per_attribute_iv,
    algorithm: 'aes-256-gcm'
  attr_encrypted :object_storage_credentials,
    key: Settings.attr_encrypted_db_key_base_32,
    mode: :per_attribute_iv,
    algorithm: 'aes-256-gcm',
    marshal: true,
    marshaler: ::Gitlab::Json,
    encode: false,
    encode_iv: false

  def provider
    object_storage_credentials[:provider] if object_storage_credentials
  end

  def entity_prefix(source_full_path)
    offline_entities_mapping[source_full_path] if offline_entities_mapping
  end

  def build_file_key(filename, source_full_path)
    "#{export_prefix}/#{entity_prefix(source_full_path)}/#{filename}"
  end

  def safe_url
    return '' if url.blank?

    Gitlab::UrlSanitizer.sanitize(url)
  end
end
