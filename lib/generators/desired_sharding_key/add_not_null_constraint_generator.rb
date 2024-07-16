# frozen_string_literal: true

module DesiredShardingKey
  class AddNotNullConstraintGenerator < Base
    class_option :validate_constraint, type: :boolean, default: true
    class_option :post_migrate, type: :boolean, default: false

    def create_add_not_null_constraint_migration
      migration_template(
        "add_not_null_constraint_migration.template",
        File.join(db_migrate_path, "add_#{table_name}_#{column_name}_not_null.rb")
      )
    end

    private

    def db_migrate_path
      dir = post_migrate? ? 'post_migrate' : 'migrate'

      super.sub("migrate", dir)
    end

    def validate?
      options[:validate_constraint]
    end

    def post_migrate?
      options[:post_migrate]
    end
  end
end
