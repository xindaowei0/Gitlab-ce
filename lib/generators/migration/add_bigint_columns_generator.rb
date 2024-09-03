# frozen_string_literal: true

require 'rails/generators/active_record'

module Migration # rubocop:disable Gitlab/BoundedContexts -- Generators can be excluded from the bounded contexts rule
  class AddBigintColumnsGenerator < ActiveRecord::Generators::Base
    source_root File.expand_path('templates', __dir__)

    attr_accessor :integer_columns

    class_option :migration_number, type: :string, required: true,
      desc: 'new migration to add bigint columns will use the timestamp before this'

    def create_migration_files
      find_int_id_columns_sql = <<~SQL.strip
        SELECT column_name FROM information_schema.columns a
        WHERE a.table_schema = 'public' AND a.table_name = '#{table_name}'
        AND (
          -- columns like "id" and "project_id"
          (a.data_type = 'integer' AND (a.column_name = 'id' OR a.column_name LIKE '%\\_id'))
          OR
          -- columns like "traversal_ids"
          (a.data_type = 'ARRAY' AND a.udt_name = '_int4' AND a.column_name LIKE '%\\_ids')
        )
        AND NOT EXISTS (
          -- skip columns when migration is in progress
          SELECT 1 FROM information_schema.columns b WHERE b.table_schema = a.table_schema AND b.table_name = a.table_name
          AND b.data_type = 'bigint' AND b.column_name = (a.column_name || '_convert_to_bigint')
        )
        AND NOT EXISTS (
          -- skip columns from partitioned tables
          SELECT 1 FROM postgres_partitions c WHERE c.schema = 'public' AND c.name = a.table_name
        )
        ORDER BY table_schema, table_name, column_name
      SQL

      @integer_columns = ApplicationRecord.connection.select_rows(find_int_id_columns_sql).flatten

      return say("There are no integer columns for #{table_name}") unless integer_columns.present?

      template(
        'initialize_conversion_of_int_columns_to_bigint.template',
        File.join(
          db_migrate_path,
          "#{migration_number_in_past(migration_number)}_initialize_conversion_of_#{table_name}_to_bigint.rb")
      )

      say <<-MESSAGE.squeeze(' ').strip
        Created the above migration to add corresponding bigint columns.
        Next steps:
          1. Ignore the newly created bigint ID columns from the model.
          2. Update your migration (#{migration_number}) to backfill the new bigint ID columns.
      MESSAGE
    end

    private

    def table_name
      name
    end

    def migration_number
      options[:migration_number]
    end

    def migration_number_in_past(migration_number)
      # rubocop:disable CodeReuse/ActiveRecord -- To avoid writing raw SQL
      last_2_migration_numbers = ActiveRecord::SchemaMigration
        .select(:version)
        .where("version <= ?", migration_number)
        .last(2)
        .pluck(:version)
      # rubocop:enable CodeReuse/ActiveRecord

      last_2_migration_numbers.sum(&:to_i) / 2
    end

    def current_milestone
      "#{version.major}.#{version.minor}"
    end

    def version
      @version ||= Gitlab.version_info
    end
  end
end
