# frozen_string_literal: true

module DesiredShardingKey
  class AddShardingKeyAssignmentTriggerGenerator < Base
    class_option :backfill_via_table, type: :string, required: true, desc: "Table to copy the sharding key from"
    class_option :backfill_via_column, type: :string, required: true, desc: "Column to copy the sharding key from"
    class_option :backfill_via_foreign_key, type: :string, required: true, desc: "Foreign key to look up the parent record"

    def create_add_sharding_key_assignment_trigger_migration
      migration_template(
        "add_sharding_key_assignment_trigger_migration.template",
        File.join(db_migrate_path, "add_#{table_name}_#{column_name}_trigger.rb")
      )
    end

    private

    def db_migrate_path
      super.sub("migrate", "post_migrate")
    end

    def backfill_via_table
      options[:backfill_via_table]
    end

    def backfill_via_column
      options[:backfill_via_column]
    end

    def backfill_via_foreign_key
      options[:backfill_via_foreign_key]
    end
  end
end
