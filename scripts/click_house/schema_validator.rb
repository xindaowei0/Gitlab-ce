# frozen_string_literal: true

module ClickHouse
  class SchemaValidator
    SCHEMA_FILENAME = "db/click_house/main.sql" # Only supporting main schema, for now

    def self.validate!
      puts "Running ClickHouse migrations..."
      migration_success = system("bundle exec rake gitlab:clickhouse:migrate:main")

      unless migration_success
        puts "ERROR: ClickHouse migration failed"
        return false
      end

      puts "Checking for schema changes..."
      git_diff_output = `git diff --name-only -- #{SCHEMA_FILENAME.shellescape}`.strip

      if $?.success?
        # rubocop:disable Rails/NegateInclude -- called without Rails context, no ActiveSupport methods available.
        schema_is_clean = !git_diff_output.include?(SCHEMA_FILENAME)
        # rubocop:enable Rails/NegateInclude

        if schema_is_clean
          puts "Schema is up to date - no changes detected"
        else
          puts "Schema has uncommitted changes after migration"
          puts "Changes detected in: #{SCHEMA_FILENAME}"
          puts "Diff output:"
          puts `git diff -- #{SCHEMA_FILENAME.shellescape}`
        end

        schema_is_clean
      else
        puts "ERROR: Git diff command failed"
        false
      end
    end
  end
end
