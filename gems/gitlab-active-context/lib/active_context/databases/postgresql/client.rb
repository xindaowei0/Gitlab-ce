# frozen_string_literal: true

module ActiveContext
  module Databases
    module Postgresql
      class Client
        include ActiveContext::Databases::Concerns::Client

        DEFAULT_POOL_SIZE = 5
        DEFAULT_POOL_TIMEOUT = 5

        def initialize(options)
          @options = options
          @pool = ConnectionPool.new(
            size: options.fetch(:pool_size, DEFAULT_POOL_SIZE),
            timeout: options.fetch(:pool_timeout, DEFAULT_POOL_TIMEOUT)
          ) do
            PG.connect(connection_params)
          end
        end

        def search(_query)
          with_connection do |conn|
            res = conn.exec('SELECT * FROM pg_stat_activity')
            QueryResult.new(res)
          end
        end

        def bulk_process(operations)
          with_connection do |conn|
            perform_bulk(conn, operations)
          end
        end

        private

        def with_connection
          @pool.with do |conn|
            yield(conn)
          end
        end

        def close
          @pool&.shutdown(&:close)
        end

        def connection_params
          {
            host: options[:host],
            port: options[:port],
            dbname: options[:database],
            user: options[:username],
            password: options[:password],
            connect_timeout: options.fetch(:connect_timeout, 5)
          }.compact
        end

        # Group operations by table_name and process each table.
        # If there is any error in the table, we do a rollback on all operations and return all refs as failed.
        def perform_bulk(conn, operations)
          failed_operations = []
          operations_by_table = operations.group_by { |op| op.keys.first }

          operations_by_table.each do |table_name, table_operations|
            begin
              queries = table_operations.map do |operation|
                op_type = operation[table_name].keys.first
                data = operation[table_name][op_type]

                case op_type
                when :upsert
                  columns = data.keys.join(', ')
                  values = data.values.map { |v| "'#{conn.escape_string(v.to_s)}'" }.join(', ')
                  update_set = data.map { |k, v| "#{k} = '#{conn.escape_string(v.to_s)}'" }.join(', ')

                  "INSERT INTO \"#{table_name}\" (#{columns})
                  VALUES (#{values})
                  ON CONFLICT (id) DO UPDATE SET #{update_set}"
                when :delete
                  "DELETE FROM \"#{table_name}\" WHERE id = #{data}"
                end
              end

              conn.transaction do
                queries.each { |query| conn.exec(query) }
              end
            rescue PG::Error => e
              failed_operations.concat(table_operations)
              ActiveContext::Config.logger.error("Failed to process operations for table #{table_name}: #{e.message}")
            end
          end

          failed_operations
        end
      end
    end
  end
end
