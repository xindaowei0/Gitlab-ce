# frozen_string_literal: true

module Gitlab
  module Database
    module MigrationHelpers
      module LooseForeignKeyHelpers
        include Gitlab::Database::SchemaHelpers

        LFK_INSERT_FUNCTION_NAME = 'insert_into_loose_foreign_keys_deleted_records'
        LFK_INSERT_FUNCTION_NAME_OVERRIDE_TABLE = 'insert_into_loose_foreign_keys_deleted_records_override_table'

        def track_record_deletions(table_name, trigger_name = nil)
          trigger_name ||= record_deletion_trigger_name(table_name)

          execute(<<~SQL.squish)
            CREATE TRIGGER #{trigger_name}
            AFTER DELETE ON #{table_name} REFERENCING OLD TABLE AS old_table
            FOR EACH STATEMENT
            EXECUTE FUNCTION #{LFK_INSERT_FUNCTION_NAME}();
          SQL
        end

        # This helper is useful to track deletions on partitions, while passing the parent table
        # to the loose_foreign_keys_deleted_records table, instead of passing the partition name.
        # To track record deletions on partitions, pass the partition information
        # in the first two arguments, but make sure to set the parent_table_identifier
        # in the third argument.
        # parent_table_identifier: Is the name of the table that is going to be saved in
        # loose_foreign_keys_deleted_records table.
        def track_record_deletions_override_table_name(table_name, table_identifier, parent_table_identifier = nil)
          parent_table_identifier ||= table_identifier

          execute(<<~SQL.squish)
            CREATE TRIGGER #{record_deletion_trigger_name(table_name)}
            AFTER DELETE ON #{table_identifier} REFERENCING OLD TABLE AS old_table
            FOR EACH STATEMENT
            EXECUTE FUNCTION
            #{LFK_INSERT_FUNCTION_NAME_OVERRIDE_TABLE}(#{connection.quote(parent_table_identifier)});
          SQL
        end

        # This method also works on tables that are not in the default schema, but
        # the full table identifier has to be passed.
        def untrack_record_deletions(table, trigger_name = nil)
          trigger_name ||= record_deletion_trigger_name(table)
          drop_trigger(table, trigger_name)
        end

        def has_loose_foreign_key?(table)
          trigger_exists?(table, record_deletion_trigger_name(table))
        end

        private

        def record_deletion_trigger_name(table)
          table_name = table.to_s.split('.').last
          "#{table_name}_loose_fk_trigger"
        end
      end
    end
  end
end
