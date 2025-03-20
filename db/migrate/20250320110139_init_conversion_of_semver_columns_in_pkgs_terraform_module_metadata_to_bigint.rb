# frozen_string_literal: true

class InitConversionOfSemverColumnsInPkgsTerraformModuleMetadataToBigint < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  TABLE = :packages_terraform_module_metadata
  COLUMNS = %i[semver_major semver_minor semver_patch]

  def up
    initialize_conversion_of_integer_to_bigint(TABLE, COLUMNS)
  end

  def down
    revert_initialize_conversion_of_integer_to_bigint(TABLE, COLUMNS)
  end
end
