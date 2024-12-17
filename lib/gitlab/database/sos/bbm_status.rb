# frozen_string_literal: true

require 'csv'

# Create a csv with the status of batched_background_migrations

module Gitlab
  module Database
    module Sos
      class BbmStatus
        def self.run(output)
          query_results = ApplicationRecord.connection.execute <<~SQL
                            SELECT
                              job_class_name,
                              table_name,
                              column_name,
                              job_arguments
                            FROM batched_background_migrations
                            WHERE status NOT IN(3, 6);
          SQL

          output.write_file('bbm_status.csv') do |f|
            CSV.open(f, 'w+') do |csv|
              # headers  [job_class_name, table_name, column_name , job_arguments]
              csv << query_results.fields
              # data
              query_results.each do |row|
                csv << row.values
              end
            end
          end
        end
      end
    end
  end
end
