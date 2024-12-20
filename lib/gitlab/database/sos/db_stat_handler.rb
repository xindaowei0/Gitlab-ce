# frozen_string_literal: true

require 'csv'

module Gitlab
  module Database
    module Sos
      class DbStatHandler
        def self.run(output)
          configs = ActiveRecord::Base.configurations

          queries = {
            # table_relation_size: DbStatQueries.table_relation_size_query
            pg_locks_stat_activity: DbStatQueries.pg_lock_stat_activity_query
            # pg_stat_user_tables: DbStatQueries.pg_stat_user_tables_query,
            # pg_stat_user_indexes: DbStatQueries.pg_stat_user_indexes_query,
            # pg_statio_user_tables: DbStatQueries.pg_statio_user_tables_query,
            # pg_statio_user_indexes: DbStatQueries.pg_statio_user_indexes_query
          }

          end_time = Time.zone.now + (5 * 60)
          running = true
          all_results = {}

          # Set up a signal handler for manual cancellation
          trap("INT") { running = false }

          while end_time.future? && running
            configs.configs_for.each do |config|
              queries.each do |key, query_method|
                results = execute_query(config, query_method)
                all_results[key] ||= []
                all_results[key] << { config: config.name, time: Time.zone.now, data: results }
              rescue StandardError => e
                logger.debug "Error querying #{query_method} for #{config.name}: #{e.message}"
              end
            end

            sleep(5)
          end

          # Write all accumulated results to CSV files
          write_results_to_csv(all_results, output)
        end

        def self.execute_query(config, query)
          ApplicationRecord.connected_to(role: config.name.to_sym) do
            ApplicationRecord.connection.execute(query)
          end
        rescue StandardError => e
          logger.error("Error executing query for #{config.name}: #{e.message}")
          []
        ensure
          ApplicationRecord.clear_active_connections!
        end

        def self.write_results_to_csv(all_results, output)
          config_timestamp_headers = %w[Config Timestamp]

          all_results.each do |query_key, results|
            output.write_file("#{query_key}.csv") do |f|
              CSV.open(f, "w+") do |csv|
                # Write headers
                csv << (config_timestamp_headers + results.first[:data].first.keys)

                # Write data
                results.each do |result|
                  result[:data].each do |row|
                    csv << ([result[:config], result[:time]] + row.values)
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
