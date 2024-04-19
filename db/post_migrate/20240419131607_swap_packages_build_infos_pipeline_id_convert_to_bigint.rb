# frozen_string_literal: true

class SwapPackagesBuildInfosPipelineIdConvertToBigint < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  TABLE_NAME = :packages_build_infos
  COLUMN_NAME = :pipeline_id
  INDEX_NAME = :index_packages_build_infos_on_pipeline_id
  COMPOSITE_INDEX_NAME = :index_packages_build_infos_package_id_pipeline_id_id
  BIGINT_INDEX_NAME = :index_packages_build_infos_on_pipeline_id_bigint
  COMPOSITE_BIGINT_INDEX_NAME = :index_packages_build_infos_package_id_pipeline_id_bigint_id

  def up
    swap
  end

  def down
    swap
  end

  def swap
    with_lock_retries(raise_on_exhaustion: true) do
      # Not locking ci_pipelines as it's an LFK column
      execute "LOCK TABLE #{TABLE_NAME} IN ACCESS EXCLUSIVE MODE"

      temp_name = quote_column_name('pipeline_id_tmp')
      id_name = quote_column_name(COLUMN_NAME)
      id_convert_to_bigint_name = quote_column_name(column_to_bigint(COLUMN_NAME))
      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{id_name} TO #{temp_name}"
      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{id_convert_to_bigint_name} TO #{id_name}"
      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{temp_name} TO #{id_convert_to_bigint_name}"

      function_name = Gitlab::Database::UnidirectionalCopyTrigger
                        .on_table(TABLE_NAME, connection: connection)
                        .name(COLUMN_NAME, column_to_bigint(COLUMN_NAME))
      execute "ALTER FUNCTION #{quote_table_name(function_name)} RESET ALL"

      # No defaults to swap as the column is not a PK one

      execute "DROP INDEX #{INDEX_NAME}"
      rename_index TABLE_NAME, BIGINT_INDEX_NAME, INDEX_NAME

      execute "DROP INDEX #{COMPOSITE_INDEX_NAME}"
      rename_index TABLE_NAME, COMPOSITE_BIGINT_INDEX_NAME, COMPOSITE_INDEX_NAME
    end
  end

  def column_to_bigint(column)
    "#{column}_convert_to_bigint"
  end
end
