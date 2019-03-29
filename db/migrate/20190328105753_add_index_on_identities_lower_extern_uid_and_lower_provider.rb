# frozen_string_literal: true

class AddIndexOnIdentitiesLowerExternUidAndLowerProvider < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  disable_ddl_transaction!

  INDEX_NAME = "index_on_identities_lower_extern_uid_and_lower_provider"

  def up
    return unless Gitlab::Database.postgresql?

    unless index_exists?(:identities, 'lower(extern_uid), lower(provider)', name: INDEX_NAME)
      add_concurrent_index(:identities, 'lower(extern_uid), lower(provider)', name: INDEX_NAME)
    end
  end

  def down
    return unless Gitlab::Database.postgresql?

    remove_concurrent_index_by_name(:identities, INDEX_NAME)
  end
end
