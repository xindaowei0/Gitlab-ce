# frozen_string_literal: true

module Gitlab
  module Database
    module Sos
      class BaseDbStatsHandler
        attr_reader :connection, :name, :output

        def initialize(connection, name, output)
          @connection = connection
          @name = name
          @output = output
        end

        def execute_query(query)
          connection.execute(DbStatsQueries.method(query).call)
        rescue StandardError => e
          Gitlab::AppLogger.error("Error executing query '#{query}': #{e.message}")
          []
        end

        def write_to_csv(query, result)
          output.write_file("#{query}.csv") do |f|
            CSV.open(f, 'w+') do |csv|
              csv << result.fields
              result.each { |row| csv << row.values }
            end
          end
        rescue StandardError => e
          Gitlab::AppLogger.error("Error writing CSV for #{query}: #{e.message}")
        end
      end
    end
  end
end
