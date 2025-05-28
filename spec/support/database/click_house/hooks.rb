# frozen_string_literal: true

# rubocop: disable Gitlab/NamespacedClass
class ClickHouseTestRunner
  include ClickHouseSchemaHelpers

  def truncate_tables
    ClickHouse::Client.configuration.databases.each_key do |db|
      # Select tables with at least one row
      query = tables_for(db).map do |table|
        "(SELECT '#{table}' AS table FROM #{table} LIMIT 1)"
      end.join(' UNION ALL ')

      next if query.empty?

      tables_with_data = ClickHouse::Client.select(query, db).pluck('table')
      tables_with_data.each do |table|
        ClickHouse::Client.execute("TRUNCATE TABLE #{table}", db)
      end
    end
  end

  def ensure_schema
    return if @ensure_schema

    clear_db

    load_schema_dump

    @ensure_schema = true
  end

  def reset_schema_cache!
    @ensure_schema = nil
  end

  private

  def load_schema_dump
    schema_dump_path = Rails.root.join("db/click_house/main.sql")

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

  def mark_all_migrations_as_run(connection)
    migrations_paths = ClickHouse::MigrationSupport::Migrator.migrations_paths(:main)
    migration_files = Dir[File.join(migrations_paths, '*.rb')]

    versions = migration_files.map { |f| File.basename(f).split('_').first }

    versions.each do |version|
      connection.execute("INSERT INTO schema_migrations (version) VALUES ('#{version}');")
    end
  end

  def tables_for(db)
    @tables ||= {}
    @tables[db] ||= lookup_tables(db) - %w[schema_migrations]
  end
end
# rubocop: enable Gitlab/NamespacedClass

RSpec.configure do |config|
  click_house_test_runner = ClickHouseTestRunner.new

  config.around(:each, :click_house) do |example|
    with_net_connect_allowed do
      click_house_test_runner.ensure_schema
      click_house_test_runner.truncate_tables

      example.run
    end
  end
end
