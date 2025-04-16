# frozen_string_literal: true

module Gitlab
  module Database
    module MigrationHelpers
      module RequireDisableDdlTransactionForMultipleLocks
        extend ActiveSupport::Concern

        class_methods do
          def skip_require_disable_ddl_transactions!
            @skip_require_disable_ddl_transactions = true
          end

          def skip_require_disable_ddl_transactions?
            @skip_require_disable_ddl_transactions
          end
        end

        def exec_migration(connection, direction)
          return super if should_skip_check?

          # In-memory tracking structures
          statement_tracking = []
          tables_locked_up_till_now = Set.new

          begin
            # Subscribe to SQL execution to track each statement
            subscription_id = ActiveSupport::Notifications.subscribe('sql.active_record') do |*args|
              event = ActiveSupport::Notifications::Event.new(*args)
              sql = event.payload[:sql].strip

              # Skip monitoring statements
              next if sql.include?('pg_locks') ||
                sql.empty? ||
                sql.start_with?('SET') ||
                sql.start_with?('BEGIN') ||
                sql.start_with?('COMMIT') ||
                sql.start_with?('ROLLBACK')

              newly_locked_tables = check_current_locks(connection) - tables_locked_up_till_now.to_a
              newly_locked_tables.each do |table|
                tables_locked_up_till_now.add(table)
              end

              # Record new statement
              current_statement = {
                number: 1 + statement_tracking.size,
                sql: sql,
                locked_tables: newly_locked_tables.uniq
              }
              statement_tracking << current_statement
            end

            # Run the migration
            super.tap do
              # After the migration completes, analyze the collected lock data
              verify_single_table_per_statement(statement_tracking)
            end
          ensure
            # Cleanup
            ActiveSupport::Notifications.unsubscribe(subscription_id) if subscription_id
          end
        end

        private

        def should_skip_check?
          return true if disable_ddl_transaction

          self.class.skip_require_disable_ddl_transactions?
        end

        def check_current_locks(connection)
          # Get current locks excluding system tables and read-only locks
          locks = connection.execute(<<-SQL)
            SELECT DISTINCT relation::regclass AS table_name
            FROM pg_locks
            WHERE relation IS NOT NULL
              AND pid = pg_backend_pid()
              AND relation::regclass::text NOT LIKE 'pg_%'
              AND relation::regclass::text NOT LIKE 'information_schema.%'
              AND relation::regclass::text NOT IN ('schema_migrations', 'ar_internal_metadata')
              AND mode NOT IN ('AccessShareLock', 'RowShareLock')
          SQL

          locks.pluck('table_name').map(&:to_s).uniq
        end

        def verify_single_table_per_statement(statement_tracking)
          # Get all tables locked across all statements
          all_locked_tables = Set.new
          table_lock_statements = []

          statement_tracking.each do |statement|
            # Skip statements with no locks
            next if statement[:locked_tables].empty?

            # Add these tables to our overall set
            statement[:locked_tables].each do |table|
              all_locked_tables.add(table)
            end

            # Check if this specific statement locked tables
            table_lock_statements << statement if statement[:locked_tables].any?
          end

          # Check if we have locks on multiple tables across the entire migration
          return unless all_locked_tables.many?

          error_message = ["This migration locks multiple tables across different statements:"]
          error_message << all_locked_tables.to_a.join(', ')

          error_message << "\nTables locked by each statement:"
          statement_tracking.each do |stmt|
            next if stmt[:locked_tables].empty?

            error_message << "  Statement ##{stmt[:number]}: #{stmt[:locked_tables].join(', ')}"
            error_message << "  SQL: #{stmt[:sql]}"
          end

          return unless table_lock_statements.many?

          error_message << "\nStatements that individually locked tables:"
          table_lock_statements.each do |stmt|
            error_message << "  Statement ##{stmt[:number]}: #{stmt[:locked_tables].join(', ')}"
            error_message << "  SQL: #{stmt[:sql]}"
          end

          error_message << "\nPlease do one of the following:"
          error_message << "  - Split this migration into smaller migrations that each lock only a single table"
          error_message << "  - Disable the outer transaction by calling disable_ddl_transaction!"
          error_message <<
            "  - Disable check if you feel it is a false positive by calling skip_require_disable_ddl_transactions!"
          raise error_message.join("\n")
        end
      end
    end
  end
end
