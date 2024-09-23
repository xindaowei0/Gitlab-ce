# frozen_string_literal: true

class DropIdxSbomSourcePackagesOnNameAndPurlType < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.5'

  INDEX_NAME = 'index_sbom_source_packages_on_name_and_purl_type'

  def up
    remove_concurrent_index_by_name :sbom_source_packages, INDEX_NAME
  end

  def down
    add_concurrent_index :sbom_source_packages, [:name, :purl_type], unique: true, name: INDEX_NAME
  end
end
