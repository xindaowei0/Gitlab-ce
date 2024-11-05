# frozen_string_literal: true

class CopyUsernamePasswordInVirtualRegistriesPackagesMavenUpstreams < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  TABLE_NAME = :virtual_registries_packages_maven_upstreams

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class Upstream < MigrationRecord
    self.table_name = TABLE_NAME

    attr_encrypted :credentials,
      mode: :per_attribute_iv,
      key: Settings.attr_encrypted_db_key_base_32,
      algorithm: 'aes-256-gcm',
      marshal: true,
      marshaler: ::Gitlab::Json,
      encode: false,
      encode_iv: false
  end

  def up
    Upstream.reset_column_information
    Upstream.find_each do |u|
      username, password = (u.credentials || {}).values_at('username', 'password')

      next unless username.present? && password.present?

      u.update!(username: username, password: password)
    end
  end

  def down
    # no op
  end
end
