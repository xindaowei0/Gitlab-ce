# frozen_string_literal: true

module DesiredShardingKey
  class ValidateForeignKeyGenerator < Base
    class_option :foreign_key_name, type: :string, required: true

    def create_validate_not_null_constraint_migration
      migration_template(
        "validate_foreign_key_migration.template",
        File.join(db_migrate_path, "validate_#{table_name}_#{column_name}_foreign_key.rb")
      )
    end

    private

    def db_migrate_path
      super.sub("migrate", "post_migrate")
    end

    def foreign_key_name
      options[:foreign_key_name]
    end
  end
end
