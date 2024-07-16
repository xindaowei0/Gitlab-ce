# frozen_string_literal: true

module DesiredShardingKey
  class AddForeignKeyGenerator < Base
    class_option :referenced_table_name, type: :string, required: true, desc: "Table the foreign key references"
    class_option :validate_constraint, type: :boolean, default: true, desc: "Validate constraint"
    class_option :post_migrate, type: :boolean, default: false

    def create_add_foreign_key_migration
      migration_template(
        "add_foreign_key_migration.template",
        File.join(db_migrate_path, "add_#{table_name}_#{column_name}_fk.rb")
      )
    end

    private

    def db_migrate_path
      dir = post_migrate? ? 'post_migrate' : 'migrate'

      super.sub("migrate", dir)
    end

    def referenced_table_name
      options[:referenced_table_name]
    end

    def validate?
      options[:validate_constraint]
    end

    def post_migrate?
      options[:post_migrate]
    end
  end
end
