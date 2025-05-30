# frozen_string_literal: true

module ClickHouse
  module MigrationSupport
    class SchemaMigration
      def initialize(connection, table_name: 'schema_migrations')
        @connection = connection
        @table_name = table_name
      end

      def ensure_table
        return if connection.table_exists?(table_name)

        query = <<~SQL
          CREATE TABLE #{table_name} (
            version LowCardinality(String),
            active UInt8 NOT NULL DEFAULT 1,
            applied_at DateTime64(6, 'UTC') NOT NULL DEFAULT now64()
          )
          ENGINE = ReplacingMergeTree(applied_at)
          PRIMARY KEY(version)
          ORDER BY (version)
        SQL

        connection.execute(query)
      end

      def all_versions
        query = <<~SQL
          SELECT version FROM #{table_name} FINAL
          WHERE active = 1
          ORDER BY (version)
        SQL

        connection.select(query).pluck('version')
      end

      def create!(**args)
        insert_sql = <<~SQL
          INSERT INTO #{table_name} (#{args.keys.join(',')}) VALUES (#{args.values.join(',')})
        SQL

        ensure_schema_migration_files!

        connection.execute(insert_sql)
      end

      def ensure_schema_migration_files!
        schema_directory = Rails.root.join("db/click_house/schema_migrations/*")
        FileUtils.rm(Dir.glob(schema_directory))

        all_versions.each do |version|
          file_name = Rails.root.join('db', 'click_house', 'schema_migrations', version.to_s)
          File.open(file_name, 'w') do |file|
            file << Digest::SHA256.hexdigest(version)
          end
        end
      end

      private

      attr_reader :connection, :table_name
    end
  end
end
