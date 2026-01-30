# frozen_string_literal: true

return if ENV['GENERATE_FRONTEND_FIXTURES_MAPPING'] == 'true'

# rubocop: disable Gitlab/NamespacedClass
class ClickHouseTestRunner
  include ClickHouseSchemaHelpers

  EXTENDED_READ_TIMEOUT = 60
  DIAGNOSTIC_TIMEOUT = 2
  SLOW_MIGRATION_THRESHOLD = 30
  QUERY_PREVIEW_LENGTH = 1000

  def truncate_tables
    with_diagnostic_timeout do
      ClickHouse::Client.configuration.databases.each_key do |db|
        tables = tables_for(db)
        next if tables.empty?

        query = tables.map do |table|
          "(SELECT '#{table}' AS table FROM #{table} LIMIT 1)"
        end.join(" UNION ALL ")

        tables_with_data = ClickHouse::Client.select(query, db).pluck("table")
        tables_with_data.each do |table|
          ClickHouse::Client.execute("TRUNCATE TABLE #{table}", db)
        end
      end
    end
  end

  def ensure_schema
    return if @ensure_schema

    start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    warn "[ClickHouse] Starting schema migration..."

    clear_db

    migrations_paths = ClickHouse::MigrationSupport::Migrator.migrations_paths(:main)
    connection = ::ClickHouse::Connection.new(:main)
    schema_migration = ClickHouse::MigrationSupport::SchemaMigration.new(connection)
    schema_migration.ensure_table
    migration_context = ClickHouse::MigrationSupport::MigrationContext.new(connection,
      migrations_paths, schema_migration)

    with_diagnostic_timeout do
      Gitlab::ExclusiveLease.skipping_transaction_check { migrate(migration_context, nil) }
    end

    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time
    if elapsed > SLOW_MIGRATION_THRESHOLD
      warn "[ClickHouse] Schema migration completed in #{elapsed.round(2)}s (SLOW)"
    else
      warn "[ClickHouse] Schema migration completed in #{elapsed.round(2)}s"
    end

    @ensure_schema = true
  end

  def reset_schema_cache!
    @ensure_schema = nil
  end

  private

  def tables_for(db)
    @tables ||= {}
    @tables[db] ||= lookup_tables(db) - %w[schema_migrations]
  end

  def with_diagnostic_timeout
    original_proc = ClickHouse::Client.configuration.http_post_proc
    ClickHouse::Client.configuration.http_post_proc = build_diagnostic_post_proc
    yield
  ensure
    ClickHouse::Client.configuration.http_post_proc = original_proc
  end

  def build_diagnostic_post_proc
    ->(url, headers, body) do
      start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      query_preview = body.is_a?(IO) ? "[IO stream]" : body.to_s[0, QUERY_PREVIEW_LENGTH]

      options = ClickHouse::HttpClient::DEFAULT_OPTIONS.merge(
        headers: headers,
        read_timeout: EXTENDED_READ_TIMEOUT
      )
      options[body.is_a?(IO) ? :body_stream : :body] = body

      begin
        response = Gitlab::HTTP.post(url, options)
        ClickHouse::Client::Response.new(response.body, response.code, response.headers)
      rescue Net::ReadTimeout, Net::OpenTimeout => e
        elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time

        warn <<~ERROR
          [ClickHouse] TIMEOUT ERROR
          Type: #{e.class}
          URL: #{url}
          Elapsed: #{elapsed.round(2)}s
          Query (first #{QUERY_PREVIEW_LENGTH} chars): #{query_preview}

          Attempting to fetch ClickHouse diagnostics...
        ERROR

        diagnostics = fetch_clickhouse_diagnostics
        warn "[ClickHouse] Diagnostics:\n#{diagnostics}"

        raise
      end
    end
  end

  def fetch_clickhouse_diagnostics
    db_config = ClickHouse::Client.configuration.databases[:main]
    return "No ClickHouse database configured" unless db_config

    diagnostic_url = db_config.url
    return "No ClickHouse URL configured" unless diagnostic_url

    query = <<~SQL
      SELECT
        query_id,
        substring(query, 1, 500) AS query_preview,
        round(elapsed, 2) AS elapsed_seconds,
        formatReadableSize(memory_usage) AS memory,
        read_rows,
        written_rows
      FROM system.processes
      FORMAT PrettyCompact
    SQL

    response = Gitlab::HTTP.post(
      diagnostic_url,
      body: query,
      timeout: DIAGNOSTIC_TIMEOUT,
      allow_local_requests: true
    )

    response.body.presence || "No active queries found in system.processes"
  rescue StandardError => e
    "Failed to fetch diagnostics: #{e.class} - #{e.message}"
  end
end
# rubocop: enable Gitlab/NamespacedClass

RSpec.configure do |config|
  click_house_test_runner = ClickHouseTestRunner.new

  config.around(:each, :click_house) do |example|
    with_net_connect_allowed do
      if example.example.metadata[:click_house] == :without_migrations
        click_house_test_runner.clear_db
        click_house_test_runner.reset_schema_cache!
      else
        click_house_test_runner.ensure_schema
        click_house_test_runner.truncate_tables
      end

      example.run
    end
  end
end
