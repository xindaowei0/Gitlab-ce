# frozen_string_literal: true

class SwapTerraformModuleMetadataSemverPatchBigintConversion < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '18.0'

  TABLE_NAME = :packages_terraform_module_metadata

  def up
    swap
  end

  def down
    swap
  end

  private

  def swap
    with_lock_retries(raise_on_exhaustion: true) do
      execute "LOCK TABLE #{TABLE_NAME} IN ACCESS EXCLUSIVE MODE"

      temp_name = quote_column_name('semver_patch_tmp')
      semver_patch_name = quote_column_name(:semver_patch)
      semver_patch_convert_to_bigint_name = quote_column_name(:semver_patch_convert_to_bigint)

      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{semver_patch_name} TO #{temp_name}"
      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{semver_patch_convert_to_bigint_name} TO #{semver_patch_name}"
      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{temp_name} TO #{semver_patch_convert_to_bigint_name}"

      function_name = rename_trigger_name(TABLE_NAME, :semver_patch, :semver_patch_convert_to_bigint)

      execute "ALTER FUNCTION #{quote_table_name(function_name)} RESET ALL"
    end
  end
end
