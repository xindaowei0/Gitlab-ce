# frozen_string_literal: true

module Gitlab
  module Database
    module MigrationHelpers
      module LooseForeignKeyHelpers
        include Gitlab::Database::SchemaHelpers

        DELETED_RECORDS_INSERT_FUNCTION_NAME = 'insert_into_loose_foreign_keys_deleted_records'
        DELETED_RECORDS_INSERT_FUNCTION_NAME_PARTITION = 'insert_into_loose_foreign_keys_deleted_records_partition'

        def track_record_deletions(table)
          execute(<<~SQL.squish)
            CREATE TRIGGER #{record_deletion_trigger_name(table)}
            AFTER DELETE ON #{table} REFERENCING OLD TABLE AS old_table
            FOR EACH STATEMENT
            EXECUTE FUNCTION #{DELETED_RECORDS_INSERT_FUNCTION_NAME}();
          SQL
        end

        def track_record_deletions_on_partition(partition_name, partition_identifier, partitioned_table_identifier)
          execute(<<~SQL.squish)
            CREATE TRIGGER #{record_deletion_trigger_name(partition_name)}
            AFTER DELETE ON #{partition_identifier} REFERENCING OLD TABLE AS old_table
            FOR EACH STATEMENT
            EXECUTE FUNCTION
            #{DELETED_RECORDS_INSERT_FUNCTION_NAME_PARTITION}(#{connection.quote(partitioned_table_identifier)});
          SQL
        end

        # This method also works on tables that are not in the default schema, but
        # the full table identifier has to be passed.
        def untrack_record_deletions(table)
          drop_trigger(table, record_deletion_trigger_name(table))
        end

        def has_loose_foreign_key?(table)
          trigger_exists?(table, record_deletion_trigger_name(table))
        end

        private

        def record_deletion_trigger_name(table)
          table_name = table.split('.').last
          "#{table_name}_loose_fk_trigger"
        end
      end
    end
  end
end
