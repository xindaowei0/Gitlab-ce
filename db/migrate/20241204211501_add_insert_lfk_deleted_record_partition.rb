# frozen_string_literal: true

class AddInsertLfkDeletedRecordPartition < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  FUNCTION_NAME = 'insert_into_loose_foreign_keys_deleted_records_partition'

  # TG_ARGV[0] is the partitioned_table identifier
  def up
    connection.execute(
      <<~SQL
        CREATE FUNCTION #{FUNCTION_NAME}() RETURNS trigger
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
    connection.execute("DROP FUNCTION #{FUNCTION_NAME}")
  end
end
