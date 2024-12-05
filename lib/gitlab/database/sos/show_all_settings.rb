# frozen_string_literal: true

require 'csv'

module Gitlab
  module Database
    module Sos
      class ShowAllSettings
        def self.run
          query_results = ApplicationRecord.connection.execute("SHOW ALL;")
          csv_file = Rails.root.join("tmp/psql_settings.csv")

          CSV.open(csv_file, 'w+b') do |csv|
            # headers [name, setting, description]
            csv << query_results.fields

            query_results.each do |row|
              csv << row.values
            end
          end
        end
      end
    end
  end
end
