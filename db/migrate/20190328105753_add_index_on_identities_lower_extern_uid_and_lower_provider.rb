# frozen_string_literal: true

class AddIndexOnIdentitiesLowerExternUidAndLowerProvider < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  disable_ddl_transaction!

  INDEX_NAME = "index_on_identities_lower_extern_uid_and_lower_provider"

  def up
    return unless Gitlab::Database.postgresql?

    execute "CREATE INDEX CONCURRENTLY #{INDEX_NAME} ON identities (LOWER(extern_uid), LOWER(provider));"
  end

  def down
    return unless Gitlab::Database.postgresql?

    remove_concurrent_index_by_name(:identities, INDEX_NAME)
  end
end
