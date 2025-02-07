# frozen_string_literal: true

module Gitlab
  module Database
    module Sos
      class DbStatsActivity < BaseDbStatsHandler
        QUERIES = %i[
          pg_constraints
          pg_role_db_setting
          read_replica_count
          pg_show_all_settings
          bbm_status
          platform_info
        ].freeze

        def run
          QUERIES.each do |query|
            result = execute_query(query)
            write_to_csv(query, result)
          end
        end
      end
    end
  end
end
