# frozen_string_literal: true

module DesiredShardingKey
  class PrepareIndexGenerator < Base
    class_option :index_name, type: :string, required: true, desc: "Name of the index on the sharding key"

    def create_add_index_migration
      migration_template(
        "prepare_index_migration.template",
        File.join(db_migrate_path, "prepare_index_#{table_name}_on_#{column_name}.rb")
      )
    end

    private

    def db_migrate_path
      super.sub("migrate", "post_migrate")
    end

    def index_name
      options[:index_name]
    end
  end
end
