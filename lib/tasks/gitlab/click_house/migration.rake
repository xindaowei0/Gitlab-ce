# frozen_string_literal: true

click_house_database_names = %i[main]

namespace :gitlab do
  namespace :clickhouse do
    namespace :migrate do
      click_house_database_names.each do |database|
        desc "GitLab | ClickHouse | Migrate the #{database} database (options: VERSION=x, VERBOSE=false, SCOPE=y)"
        task database, [:skip_unless_configured] => :environment do |_t, args|
          if args[:skip_unless_configured] && !::ClickHouse::Client.database_configured?(database)
            puts "The '#{database}' ClickHouse database is not configured, skipping migrations"
            next
          end

          migrate(:up, database)
          dump(database)
        end
      end
    end

    namespace :rollback do
      click_house_database_names.each do |database|
        desc "GitLab | ClickHouse | Rolls the #{database} database back to the previous version " \
             "(specify steps w/ STEP=n)"
        task database => :environment do
          migrate(:down, database)
          dump(database)
        end
      end
    end

    namespace :load_schema do
      click_house_database_names.each do |database|
        desc "GitLab | ClickHouse | Load the #{database} database from schema dump"
        task database, [:skip_unless_configured] => :environment do |_t, args|
          if args[:skip_unless_configured] && !::ClickHouse::Client.database_configured?(database)
            puts "The '#{database}' ClickHouse database is not configured, skipping load"
            next
          end

          load_schema(database)
        end
      end
    end

    private

    def load_schema(database)
      puts database.inspect
      schema_dump_path = Rails.root.join("db/click_house/#{database}.sql")

      raise "ClickHouse schema dump not found at #{schema_dump_path}" unless File.exist?(schema_dump_path)

      schema_sql = File.read(schema_dump_path)

      ClickHouse::Client.configuration.databases.each_key do |db|
        connection = ::ClickHouse::Connection.new(db)

        # CH doesn't support multiple statements by default
        schema_sql.split(';').each do |statement|
          next if statement.strip.empty?

          connection.execute("#{statement};")
        end

        mark_all_migrations_as_run(connection)
      end
    end

    def format_create_table(statement)
      statement
        .gsub(/(CREATE TABLE \w+ \()/) { |m| "#{m}\n" }
        .gsub(/, `/, ",\n`")
        .gsub(/\) ENGINE/, "\n)\nENGINE")
        .gsub(/ PRIMARY KEY/, "\nPRIMARY KEY")
        .gsub(/ PARTITION BY/, "\nPARTITION BY")
        .gsub(/ ORDER BY/, "\nORDER BY")
        .gsub(/ SETTINGS/, "\nSETTINGS")
        .gsub(/ TTL /, "\nTTL ")
    end

    def format_materialized_view(statement)
      statement
        .gsub(/(CREATE MATERIALIZED VIEW \w+ TO \w+ \()/) { |m| "#{m}\n" }
        .gsub(", `", ",\n`")
        .gsub(") AS SELECT", "\n) AS\nSELECT")
        .gsub(") AS WITH", "\n) AS\nWITH")
        .gsub(" FROM ", "\nFROM ")
        .gsub(" GROUP BY ", "\nGROUP BY ")
        .gsub(" ORDER BY ", "\nORDER BY ")
    end

    def dump(database)
      tables_query = <<~SQL
      SELECT
        name,
        engine,
        create_table_query
      FROM system.tables
      WHERE
        database = {database:String}
      SQL

      connection = ClickHouse::Connection.new(database)
      database_name = connection.database_name
      database_name_prefix = "#{database_name}."

      query = ClickHouse::Client::Query.new(
        raw_query: tables_query,
        placeholders: { database: database_name }
      )

      rows = connection.select(query)

      tables = rows
                 .select { |row| row['engine'].include?('MergeTree') }
                 .sort_by { |row| row['name'] }

      schema = tables.map do |row|
        format_create_table(row['create_table_query'].gsub(database_name_prefix, ''))
      end

      materialized_views = rows
                             .select { |row| row['engine'] == 'MaterializedView' }
                             .sort_by { |row| row['name'] }

      materialized_views.each do |row|
        schema << format_materialized_view(row['create_table_query'].gsub(database_name_prefix, ''))
      end

      File.write(Rails.root.join('db', 'click_house', "#{database}.sql"), schema.join(";\n\n\n"))
    end

    def check_target_version
      return unless target_version

      version = ENV['VERSION']

      return if ClickHouse::Migration::MIGRATION_FILENAME_REGEXP.match?(version) || /\A\d+\z/.match?(version)

      raise "Invalid format of target version: `VERSION=#{version}`"
    end

    def target_version
      ENV['VERSION'].to_i if ENV['VERSION'] && !ENV['VERSION'].empty?
    end

    def migrate(direction, database)
      require_relative '../../../../lib/click_house/migration_support/schema_migration'
      require_relative '../../../../lib/click_house/migration_support/migration_context'
      require_relative '../../../../lib/click_house/migration_support/migrator'

      check_target_version

      scope = ENV['SCOPE']
      step = ENV['STEP'] ? Integer(ENV['STEP']) : nil
      step = 1 if step.nil? && direction == :down
      raise ArgumentError, 'STEP should be a positive number' if step.present? && step < 1

      verbose_was = ::ClickHouse::Migration.verbose
      ClickHouse::Migration.verbose = ENV['VERBOSE'] ? ENV['VERBOSE'] != 'false' : true

      migrations_paths = ::ClickHouse::MigrationSupport::Migrator.migrations_paths(database)
      connection = ::ClickHouse::Connection.new(database)
      schema_migration = ClickHouse::MigrationSupport::SchemaMigration.new(connection)
      schema_migration.ensure_table

      migration_context = ClickHouse::MigrationSupport::MigrationContext.new(connection, migrations_paths,
        schema_migration)

      migrations_ran = migration_context.public_send(direction, target_version, step) do |migration|
        scope.blank? || scope == migration.scope
      end

      puts('No migrations ran.') unless migrations_ran&.any?
    ensure
      ClickHouse::Migration.verbose = verbose_was
    end
  end
end
