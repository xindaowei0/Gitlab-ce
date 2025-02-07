# frozen_string_literal: true

module Gitlab
  module Database
    module Sos
      class BaseDbStatsHandler
        attr_reader :output

        def initialize(output)
          @output = output
        end

        def execute_query(query, database: nil)
          sql = DbStatsQueries.method(query).call

          connection = if database
                         ApplicationRecord.connection.pool.with_connection(role: database.name.to_sym)
                       else
                         ApplicationRecord.connection
                       end

          connection.execute(sql)
        rescue StandardError => e
          Gitlab::AppLogger.error(
            if database # rubocop:disable Cop/LineBreakAroundConditionalBlock: -- does not make sense here
              "Error executing query '#{query}' for #{database.name}: #{e.message}"
            else
              "Error executing query '#{query}': #{e.message}"
            end
          )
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
