# frozen_string_literal: true

class AddInsertLfkDeletedRecordPartition < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  # TG_ARGV[0] is the partitioned_table identifier
  def up
    connection.execute(
      <<~SQL
        CREATE FUNCTION #{function_name}() RETURNS trigger
            LANGUAGE plpgsql
            AS $$
        BEGIN
          INSERT INTO loose_foreign_keys_deleted_records
          (fully_qualified_table_name, primary_key_value)
          SELECT TG_ARGV[0], old_table.id FROM old_table;

          RETURN NULL;
        END
        $$;
      SQL
    )
  end

  def down
    connection.execute("DROP FUNCTION #{function_name}")
  end

  def function_name
    Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers::LFK_INSERT_FUNCTION_NAME_OVERRIDE_TABLE
  end
end
