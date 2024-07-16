# frozen_string_literal: true

module DesiredShardingKey
  class AddIndexGenerator < Base
    class_option :index_name, type: :string, required: true, desc: "Name of the index on the sharding key"
    class_option :post_migrate, type: :boolean, default: false

    def create_add_index_migration
      migration_template(
        "add_index_migration.template",
        File.join(db_migrate_path, "index_#{table_name}_on_#{column_name}.rb")
      )
    end

    private

    def db_migrate_path
      dir = post_migrate? ? 'post_migrate' : 'migrate'

      super.sub("migrate", dir)
    end

    def index_name
      options[:index_name]
    end

    def post_migrate?
      options[:post_migrate]
    end
  end
end
