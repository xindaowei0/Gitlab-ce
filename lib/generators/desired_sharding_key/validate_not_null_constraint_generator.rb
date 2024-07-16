# frozen_string_literal: true

module DesiredShardingKey
  class ValidateNotNullConstraintGenerator < Base
    class_option :not_null_constraint_name, type: :string, required: true

    def create_validate_not_null_constraint_migration
      migration_template(
        "validate_not_null_constraint_migration.template",
        File.join(db_migrate_path, "validate_#{table_name}_#{column_name}_not_null.rb")
      )
    end

    private

    def db_migrate_path
      super.sub("migrate", "post_migrate")
    end

    def not_null_constraint_name
      options[:not_null_constraint_name]
    end
  end
end
