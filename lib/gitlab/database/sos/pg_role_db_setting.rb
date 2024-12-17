# frozen_string_literal: true

require 'csv'

# Create a csv with all the pg_role_db_setting values

module Gitlab
  module Database
    module Sos
      class PgRoleDbSetting
        def self.run(output)
          query_results = ApplicationRecord.connection.execute('select * from pg_db_role_setting;')

          output.write_file('pg_role_db_setting.csv') do |f|
            CSV.open(f, 'w+') do |csv|
              # headers  [setdatabase, setrole, setconfig]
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
