# frozen_string_literal: true

module DesiredShardingKey
  class PrepareConstraintValidationGenerator < Base
    class_option :index_name, type: :string, required: true, desc: "Name of the index on the sharding key"
    class_option :foreign_key_name, type: :string, required: true
    class_option :not_null_constraint_name, type: :string, required: true

    def create_add_index_migration
      migration_template(
        "prepare_constraint_validation_migration.template",
        File.join(db_migrate_path, "prepare_#{table_name}_#{column_name}_constraint_validation.rb")
      )
    end

    private

    def db_migrate_path
      super.sub("migrate", "post_migrate")
    end

    def index_name
      options[:index_name]
    end

    def foreign_key_name
      options[:foreign_key_name]
    end

    def not_null_constraint_name
      options[:not_null_constraint_name]
    end
  end
end
