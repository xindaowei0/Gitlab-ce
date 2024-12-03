# frozen_string_literal: true

class ReplaceUniqueIvIndexesOnVirtualRegistriesPackagesMavenUpstreams < Gitlab::Database::Migration[2.2]
  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  #
  # To disable transactions uncomment the following line and remove these
  # comments:
  disable_ddl_transaction!
  #
  # Configure the `gitlab_schema` to perform data manipulation (DML).
  # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
  # restrict_gitlab_migration gitlab_schema: :gitlab_main

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
  milestone '17.7'

  TABLE_NAME = :virtual_registries_packages_maven_upstreams
  OLD_ENC_USERNAME_IV_INDEX = 'index_virtual_reg_pkgs_maven_upstreams_on_uniq_enc_username_iv'
  NEW_ENC_USERNAME_IV_INDEX = 'index_virtual_reg_pkgs_maven_upstreams_on_uniq_non_nil_uname_iv'

  OLD_ENC_PASSWORD_IV_INDEX = 'index_virtual_reg_pkgs_maven_upstreams_on_uniq_non_nil_uname_iv'
  NEW_ENC_PASSWORD_IV_INDEX = 'index_virtual_reg_pkgs_maven_upstreams_on_uniq_non_nil_pword_iv'

  def up
    add_concurrent_index TABLE_NAME, :encrypted_username_iv, unique: true, name: NEW_ENC_USERNAME_IV_INDEX,
      where: 'encrypted_username_iv IS NOT NULL'
    add_concurrent_index TABLE_NAME, :encrypted_password_iv, unique: true, name: NEW_ENC_PASSWORD_IV_INDEX,
      where: 'encrypted_password_iv IS NOT NULL'

    remove_concurrent_index_by_name TABLE_NAME, OLD_ENC_USERNAME_IV_INDEX
    remove_concurrent_index_by_name TABLE_NAME, OLD_ENC_PASSWORD_IV_INDEX
  end

  def down
    add_concurrent_index TABLE_NAME, :encrypted_username_iv, unique: true, name: OLD_ENC_USERNAME_IV_INDEX
    add_concurrent_index TABLE_NAME, :encrypted_password_iv, unique: true, name: OLD_ENC_PASSWORD_IV_INDEX

    remove_concurrent_index_by_name TABLE_NAME, NEW_ENC_USERNAME_IV_INDEX
    remove_concurrent_index_by_name TABLE_NAME, NEW_ENC_PASSWORD_IV_INDEX
  end
end
