# frozen_string_literal: true

module DesiredShardingKey
  class AddColumnGenerator < Base
    def create_add_column_migration
      migration_template(
        "add_column_migration.template",
        File.join(db_migrate_path, "add_#{column_name}_to_#{table_name}.rb")
      )
    end
  end
end
