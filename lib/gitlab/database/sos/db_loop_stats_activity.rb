# frozen_string_literal: true

require 'csv'

module Gitlab
  module Database
    module Sos
      class DbLoopStatsActivity < BaseDbStatsHandler
        DURATION = 5.minutes
        TIME = 5.seconds

        QUERIES = %i[
          table_relation_size
          pg_lock_stat_activity
          pg_stat_user_tables
          pg_stat_user_indexes
          pg_statio_user_tables
          pg_statio_user_indexes
        ].freeze

        def run
          running = true
          duration = Time.zone.now + DURATION

          # Set up a signal handler for manual cancellation
          trap("INT") { running = false }
          while duration.future? && running
            QUERIES.each do |query|
              result = execute_query(query)
              write_to_csv(query, result)
            end
            sleep(TIME)
          end
        end

        def write_to_csv(query, result)
          timestamp = Time.zone.now.strftime("%Y%m%d_%H%M%S")
          file_path = File.join(name, query.to_s, "#{timestamp}.csv")

          output.write_file(file_path) do |f|
            CSV.open(f, "w+") do |csv|
              csv << (%w[timestamp] + result.fields)
              result.each { |row| csv << ([Time.zone.now] + row.values) }
            end
          end
        rescue StandardError => e
          Gitlab::AppLogger.error("Error writing CSV for #{query}: #{e.message}")
        end
      end
    end
  end
end
